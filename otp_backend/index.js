const express = require('express');
const axios = require('axios');
const cors = require('cors');
const bodyParser = require('body-parser');
const admin = require('firebase-admin');
const multer = require('multer');
const cloudinary = require('cloudinary').v2;
require('dotenv').config();

const app = express();

// CORS configuration - allow all origins for development
app.use(cors({
  origin: '*',
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: true
}));

// Body parser MUST come before routes
app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// --- MULTER SETUP ---
const storage = multer.memoryStorage();
const upload = multer({ storage: storage });

// --- CLOUDINARY SETUP ---
console.log('Initializing Cloudinary...');
console.log('Cloud Name:', process.env.CLOUDINARY_CLOUD_NAME || 'Missing');
console.log('API Key:', process.env.CLOUDINARY_API_KEY ? 'Present' : 'Missing');
console.log('API Secret:', process.env.CLOUDINARY_API_SECRET ? 'Present' : 'Missing');
console.log('Upload Preset:', process.env.CLOUDINARY_UPLOAD_PRESET || 'Not Set');

cloudinary.config({
  cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
  api_key: process.env.CLOUDINARY_API_KEY,
  api_secret: process.env.CLOUDINARY_API_SECRET
});

// --- FIREBASE ADMIN SDK ---
// IMPORTANT: Place your service-account.json in the same directory
try {
  const serviceAccount = require("./service-account.json");
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
  });
  console.log("Firebase Admin SDK initialized successfully.");
} catch (error) {
  console.error("CRITICAL: Failed to initialize Firebase Admin SDK. Make sure service-account.json exists.");
  console.error(error.message);
}

// In-memory store for OTPs (For production, use a DB like Redis or Firestore)
// Format: { "identifier": { code: "123456", expires: 16723456789 } }
const otpStore = new Map();

// --- CONFIGURATION ---
const brevoKey = process.env.BREVO_API_KEY;
const fromEmail = process.env.FROM_EMAIL || 'your-verified-sender@example.com';

/**
 * Test endpoint to verify body-parser is working
 */
app.post('/test', (req, res) => {
  console.log('Test endpoint hit');
  console.log('Request body:', req.body);
  res.json({ success: true, received: req.body });
});

/**
 * Generate a 6-digit OTP and send it via email or "send" via phone (console log for now)
 */
app.post('/send-otp', async (req, res) => {
  const { email, phone, purpose } = req.body;
  const identifier = email || phone;

  if (!identifier) {
    return res.status(400).json({ success: false, message: 'Email or Phone is required' });
  }

  // If purpose is reset, check if user exists in Firebase
  if (purpose === 'reset') {
    try {
      if (email) {
        await admin.auth().getUserByEmail(email);
      } else if (phone) {
        await admin.auth().getUserByPhoneNumber(phone);
      }
    } catch (error) {
       return res.status(404).json({ success: false, message: 'User not found in Firebase.' });
    }
  }

  // 1. Generate 6-digit code
  const otpCode = Math.floor(100000 + Math.random() * 900000).toString();
  
  // 2. Set expiry (5 minutes from now)
  const expiry = Date.now() + 5 * 60 * 1000;
  otpStore.set(identifier, { otpCode, expiry });

  // 3. Send via Email if applicable (asynchronously, don't wait)
  if (email) {
    console.log(`OTP for ${email}: ${otpCode}`);
    // Send email using Brevo API
    axios.post('https://api.brevo.com/v3/smtp/email', {
      sender: {
        name: 'Fertile-U Support',
        email: fromEmail
      },
      to: [{ email: email }],
      subject: 'Your Verification Code',
      htmlContent: `
        <div style="font-family: sans-serif; padding: 20px; border: 1px solid #eee; border-radius: 10px;">
          <h2 style="color: #FF7B54;">Verification Code</h2>
          <p>Use the code below to verify your account:</p>
          <div style="font-size: 32px; font-weight: bold; letter-spacing: 5px; color: #333; margin: 20px 0;">
            ${otpCode}
          </div>
          <p style="color: #666; font-size: 12px;">This code will expire in 5 minutes.</p>
        </div>
      `
    }, {
      headers: {
        'api-key': brevoKey,
        'Content-Type': 'application/json',
        'Accept': 'application/json'
      }
    }).then(() => {
      console.log(`Brevo: Email sent successfully to ${email}`);
    }).catch((error) => {
      console.error('Brevo Error:', error.response ? error.response.data : error.message);
    });
  } else if (phone) {
    console.log(`[SMS SIMULATION] To: ${phone}, Message: Your verification code is ${otpCode}`);
  }

  // Return immediately with debug code (don't wait for email)
  return res.json({ 
    success: true, 
    message: 'OTP sent successfully',
    debug_code: otpCode 
  });
});

/**
 * Verify the OTP code
 */
app.post('/verify-otp', (req, res) => {
  console.log('=== DEBUG: Verify OTP Request ===');
  console.log('Request body:', JSON.stringify(req.body, null, 2));
  
  const { email, phone, identifier: bodyIdentifier, otp } = req.body;
  const identifier = bodyIdentifier || email || phone;

  console.log('Extracted values:');
  console.log('  email:', email);
  console.log('  phone:', phone);
  console.log('  bodyIdentifier:', bodyIdentifier);
  console.log('  otp:', otp);
  console.log('  Final identifier:', identifier);

  if (!identifier || !otp) {
    console.log('ERROR: Missing identifier or OTP');
    return res.status(400).json({ success: false, message: 'Identifier and OTP are required' });
  }

  const storedData = otpStore.get(identifier);

  if (!storedData) {
    return res.status(400).json({ success: false, message: 'No OTP found for this identifier. Received: ' + identifier });
  }

  if (Date.now() > storedData.expiry) {
    otpStore.delete(identifier);
    return res.status(400).json({ success: false, message: 'OTP has expired' });
  }

  if (storedData.otpCode === otp) {
    // Note: We DON'T delete the OTP yet if we need it for the next reset-password step
    storedData.verified = true;
    return res.json({ success: true, message: 'OTP verified successfully' });
  } else {
    return res.status(400).json({ success: false, message: 'Invalid OTP code' });
  }
});

/**
 * Reset Firebase Password securely using Admin SDK
 */
app.post('/reset-password', async (req, res) => {
  const { email, phone, identifier: bodyIdentifier, otp, newPassword } = req.body;
  const identifier = bodyIdentifier || email || phone;

  if (!identifier || !otp || !newPassword) {
    return res.status(400).json({ success: false, message: 'Missing required fields' });
  }

  const storedData = otpStore.get(identifier);

  if (!storedData || storedData.otpCode !== otp || !storedData.verified) {
    return res.status(400).json({ success: false, message: 'Invalid or unverified OTP' });
  }

  try {
    let userRecord;
    const isEmail = identifier.includes('@');
    
    if (isEmail) {
      userRecord = await admin.auth().getUserByEmail(identifier);
    } else {
      userRecord = await admin.auth().getUserByPhoneNumber(identifier);
    }

    await admin.auth().updateUser(userRecord.uid, {
      password: newPassword
    });

    otpStore.delete(identifier); // Cleanup
    return res.json({ success: true, message: 'Password updated successfully' });
  } catch (error) {
    console.error('Reset Error:', error);
    return res.status(500).json({ success: false, message: 'Failed to reset password: ' + error.message });
  }
});

/**
 * Handle Profile Image Upload to Cloudinary and update Firebase
 */
app.post('/upload-profile-image', upload.single('image'), async (req, res) => {
  try {
    const { uid } = req.body;
    
    if (!uid) {
      return res.status(400).json({ success: false, message: 'User UID is required' });
    }
    
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'No image file provided' });
    }

    console.log(`Uploading image for user: ${uid}`);

    // Convert buffer to base64 for Cloudinary upload
    const fileBase64 = `data:${req.file.mimetype};base64,${req.file.buffer.toString('base64')}`;

    // Upload to Cloudinary using the Unsigned Preset (now with API Key/Secret for custom public_id)
    const uploadOptions = {
      folder: 'profile_images',
      public_id: uid, // Use UID to ensure user only has one active profile image
      overwrite: true,
      resource_type: 'auto'
    };

    // Only add upload_preset if it's defined in environment
    if (process.env.CLOUDINARY_UPLOAD_PRESET) {
      uploadOptions.upload_preset = process.env.CLOUDINARY_UPLOAD_PRESET;
    }

    const result = await cloudinary.uploader.upload(fileBase64, uploadOptions);

    console.log('Cloudinary Upload Success:', result.secure_url);

    // Update Firebase User Profile with the new URL
    await admin.auth().updateUser(uid, {
      photoURL: result.secure_url
    });

    return res.json({ 
      success: true, 
      message: 'Profile image updated successfully',
      url: result.secure_url 
    });

  } catch (error) {
    console.error('Upload Error:', error);
    // Log more specific error details if available from Cloudinary or Firebase
    const errorMessage = error.message || 'Unknown error during upload';
    return res.status(500).json({ 
      success: false, 
      message: 'Upload failed: ' + errorMessage,
      details: error.http_code ? `Cloudinary Error ${error.http_code}` : null
    });
  }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Enhanced OTP Backend (Firebase Admin) running on port ${PORT}`);
});
