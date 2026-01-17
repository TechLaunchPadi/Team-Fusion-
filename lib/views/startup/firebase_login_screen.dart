import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/startup/firebase_signup_screen.dart';
import 'package:fertility_tracker/views/startup/firebase_forgot_password_screen.dart';
import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';

class FirebaseLoginScreen extends StatefulWidget {
  const FirebaseLoginScreen({super.key});

  @override
  State<FirebaseLoginScreen> createState() => _FirebaseLoginScreenState();
}

class _FirebaseLoginScreenState extends State<FirebaseLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  void _updateState() {
    setState(() {});
  }

  bool _isFormValid(AuthViewModel model) {
    return model.emailLogin.text.trim().isNotEmpty &&
        model.passwordLogin.text.trim().length >= 6;
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<AuthViewModel>(
      autoDispose: false,
      onModelReady: (model) {
        final savedEmail = model.cache.getStringPreference('remembered_email');
        if (savedEmail != null) {
          model.emailLogin.text = savedEmail;
          model.rememberMe = true;
        } else {
          model.emailLogin.clear();
          model.rememberMe = false;
        }
        model.passwordLogin.clear();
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
                    // Logo
                    Image.asset(
                      'assets/images/fetlogo.png',
                      height: 100.h,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.favorite,
                        color: AppColors.logoOrange,
                        size: 50,
                      ),
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'Welcome Back',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Sign in to access your fertility tracking\ndashboard',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.ontextcolor,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Email Address
                    _buildFieldLabel('Email Address'),
                    _buildTextField(
                      controller: model.emailLogin,
                      hint: 'user@example.com',
                      prefix: Iconsax.sms,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20.h),

                    // Password
                    _buildFieldLabel('Password'),
                    _buildTextField(
                      controller: model.passwordLogin,
                      hint: '********',
                      prefix: Iconsax.lock,
                      obscureText: !_isPasswordVisible,
                      suffix: IconButton(
                        icon: Icon(
                          _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                          size: 20.sp,
                          color: AppColors.ontextcolor,
                        ),
                        onPressed: () => setState(
                          () => _isPasswordVisible = !_isPasswordVisible,
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 16.h),

                    // Remember me & Forgot Password
                    Row(
                      children: [
                        SizedBox(
                          height: 24.h,
                          width: 24.w,
                          child: Checkbox(
                            value: model.rememberMe,
                            activeColor: AppColors.fertilebutton,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            side: const BorderSide(
                              color: AppColors.inputSideColor,
                            ),
                            onChanged: (value) {
                              model.rememberMe = value ?? false;
                              model.notifyListeners();
                            },
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Remember me',
                          style: TextStyle(
                            color: AppColors.darkText,
                            fontSize: 14.sp,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const FirebaseForgotPasswordScreen(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 8.h,
                              horizontal: 4.w,
                            ),
                            child: Text(
                              'Forgot password?',
                              style: TextStyle(
                                color: AppColors.darkText,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                              ),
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
                                  await model.processLogin();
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
                            'Or sign in with',
                            style: TextStyle(
                              color: AppColors.ontextcolor,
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
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),

                    // Signup Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don\'t have an account? ',
                          style: TextStyle(
                            color: AppColors.ontextcolor,
                            fontSize: 14.sp,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => const FirebaseSignupScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Sign up',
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
        hintStyle: TextStyle(color: AppColors.ontextcolor.withOpacity(0.5)),
        prefixIcon: Icon(prefix, size: 20.sp, color: AppColors.ontextcolor),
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
