// ignore_for_file: use_build_context_synchronously

import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/startup/firebase_login_screen.dart';
import 'package:fertility_tracker/views/startup/terms_conditions_screen.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class FirebaseSignupScreen extends StatefulWidget {
  const FirebaseSignupScreen({super.key});

  @override
  State<FirebaseSignupScreen> createState() => _FirebaseSignupScreenState();
}

class _FirebaseSignupScreenState extends State<FirebaseSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _acceptedTerms = false;

  @override
  void initState() {
    super.initState();
  }

  void _updateState() {
    setState(() {});
  }

  bool _isFormValid(AuthViewModel model) {
    return model.fname.text.trim().isNotEmpty &&
        model.email.text.trim().isNotEmpty &&
        model.phonenumber.text.trim().isNotEmpty &&
        model.password.text.trim().isNotEmpty &&
        model.confirmPassword.text.trim().isNotEmpty &&
        _acceptedTerms;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<AuthViewModel>(
      autoDispose: false,
      onModelReady: (model) {
        // Clear previous values if any
        model.fname.clear();
        model.lname.clear();
        model.email.clear();
        model.phonenumber.clear();
        model.password.clear();
        model.confirmPassword.clear();
      },
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
              child: Form(
                key: _formKey,
                onChanged: _updateState,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: 20.h),
                    // Small Logo
                    Image.asset(
                      'assets/images/fetlogo.png',
                      height: 100.h,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.favorite,
                        color: AppColors.logoOrange,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Create Your Account',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Start tracking your fertility journey today',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Full Name Field
                    _buildFieldLabel('Full Name'),
                    _buildTextField(
                      controller: model.fname,
                      hint: 'Jane Doe',
                      prefix: Iconsax.user,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    // Email Field
                    _buildFieldLabel('Email Address'),
                    _buildTextField(
                      controller: model.email,
                      hint: 'user@example.com',
                      prefix: Iconsax.sms,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        ).hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    // Phone number
                    _buildFieldLabel('Phone number'),
                    _buildTextField(
                      controller: model.phonenumber,
                      hint: '+234 800 000 0000',
                      prefix: Iconsax.call,
                      keyboardType: TextInputType.phone,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your phone number';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    // Password
                    _buildFieldLabel('Password'),
                    _buildTextField(
                      controller: model.password,
                      hint: '********',
                      prefix: Iconsax.lock,
                      obscureText: !_isPasswordVisible,
                      suffix: IconButton(
                        icon: Icon(
                          _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                          size: 20.sp,
                          color: AppColors.mutedText,
                        ),
                        onPressed: () => setState(
                          () => _isPasswordVisible = !_isPasswordVisible,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    // Confirm Password
                    _buildFieldLabel('Confirm Password'),
                    _buildTextField(
                      controller: model.confirmPassword,
                      hint: '********',
                      prefix: Iconsax.lock,
                      obscureText: !_isConfirmPasswordVisible,
                      suffix: IconButton(
                        icon: Icon(
                          _isConfirmPasswordVisible
                              ? Iconsax.eye
                              : Iconsax.eye_slash,
                          size: 20.sp,
                          color: AppColors.mutedText,
                        ),
                        onPressed: () => setState(
                          () => _isConfirmPasswordVisible =
                              !_isConfirmPasswordVisible,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != model.password.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 12.h),
                    // Terms and Conditions Checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 24.h,
                          width: 24.w,
                          child: Checkbox(
                            value: _acceptedTerms,
                            activeColor: AppColors.fertilebutton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            side: const BorderSide(
                              color: AppColors.inputSideColor,
                            ),
                            onChanged: (value) {
                              setState(() {
                                _acceptedTerms = value ?? false;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              text: 'I agree to the ',
                              style: TextStyle(
                                color: AppColors.ontextcolor,
                                fontSize: 14.sp,
                                fontFamily: 'Inter',
                              ),
                              children: [
                                TextSpan(
                                  text: 'Terms & Conditions',
                                  style: const TextStyle(
                                    color: AppColors.fertilebutton,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                  ),
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const TermsConditionsScreen(),
                                        ),
                                      );
                                    },
                                ),
                                const TextSpan(text: ' of Fertile-U'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 32.h),

                    // Next Button
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: ElevatedButton(
                        onPressed: (model.isLoading || !_isFormValid(model))
                            ? null
                            : () async {
                                if (_formKey.currentState!.validate()) {
                                  await model.processSignup();
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isFormValid(model)
                              ? AppColors.fertilebutton
                              : AppColors.buttonDisabled,
                          foregroundColor: _isFormValid(model)
                              ? Colors.white
                              : AppColors.mutedText,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Divider
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: AppColors.inputSideColor),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            'Or sign up with',
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: AppColors.inputSideColor),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),

                    // Google Button
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: OutlinedButton(
                        onPressed: model.isLoading
                            ? null
                            : () => model.signInWithGoogle(context),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.buttonDisabled,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/google.png',
                              height: 24.h,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                    Icons.g_mobiledata,
                                    color: Colors.red,
                                  ),
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              'Continue with Google',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Login Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 14.sp,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const FirebaseLoginScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Sign in',
                            style: TextStyle(
                              color: AppColors.darkText,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFieldLabel(String label) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefix,
    Widget? suffix,
    bool obscureText = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: TextStyle(fontSize: 16.sp, color: AppColors.darkText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.mutedText.withOpacity(0.5)),
        prefixIcon: Icon(prefix, size: 20.sp, color: AppColors.mutedText),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.inputSideColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.inputSideColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(
            color: AppColors.fertilebutton,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
