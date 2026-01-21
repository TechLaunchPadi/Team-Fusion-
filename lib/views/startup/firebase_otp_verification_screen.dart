import 'dart:async';
import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/startup/firebase_new_password_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fertility_tracker/utils/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FirebaseOtpVerificationScreen extends StatefulWidget {
  final String email;
  final bool isMfa;
  final bool isPasswordReset;
  final bool isAccountVerification;
  final MultiFactorResolver? mfaResolver;
  final PhoneMultiFactorInfo? mfaHint;

  const FirebaseOtpVerificationScreen({
    super.key,
    required this.email,
    this.isMfa = false,
    this.isPasswordReset = false,
    this.isAccountVerification = false,
    this.mfaResolver,
    this.mfaHint,
  });

  @override
  State<FirebaseOtpVerificationScreen> createState() =>
      _FirebaseOtpVerificationScreenState();
}

class _FirebaseOtpVerificationScreenState
    extends State<FirebaseOtpVerificationScreen> {
  final List<TextEditingController> _controllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  int _timerSeconds = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    for (int i = 0; i < _focusNodes.length; i++) {
      final node = _focusNodes[i];
      node.addListener(() {
        if (mounted) setState(() {});
      });
      node.onKeyEvent = (node, event) {
        if (event is KeyDownEvent &&
            event.logicalKey == LogicalKeyboardKey.backspace) {
          if (_controllers[i].text.isEmpty && i > 0) {
            _focusNodes[i - 1].requestFocus();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      };
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timerSeconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timerSeconds > 0) {
        setState(() => _timerSeconds--);
      } else {
        _timer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((e) => e.text).join();

  String _maskEmail(String email) {
    if (email.isEmpty) return email;
    if (email.contains('@')) {
      final parts = email.split('@');
      final local = parts[0];
      final domain = parts[1];
      if (local.length <= 2) {
        return "${local[0]}*@$domain";
      }
      return "${local.substring(0, 2)}***${local[local.length - 1]}@$domain";
    } else {
      // Handle phone number masking
      if (email.length > 5) {
        return "${email.substring(0, 4)}******${email.substring(email.length - 2)}";
      }
      return email;
    }
  }

  void _handleVerify(AuthViewModel model) async {
    if (_otp.length < 6) return;

    if (widget.isAccountVerification) {
      print('=== DEBUG: Account Verification ===');
      print('widget.email: "${widget.email}"');
      print('OTP entered: "$_otp"');
      await model.processVerifySignupOtp(email: widget.email, smsCode: _otp);
    } else if (widget.isPasswordReset) {
      print('=== DEBUG: From OTP Screen ===');
      print('widget.email: "${widget.email}"');
      print('OTP entered: "$_otp"');
      await model.processVerifyResetEmailOtp(
        email: widget.email,
        smsCode: _otp,
      );
    } else if (widget.isMfa) {
      if (model.mfaVerificationId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please wait for the code to be sent or resend it.'),
          ),
        );
        return;
      }
      await model.resolveMfa(
        resolver: widget.mfaResolver!,
        verificationId: model.mfaVerificationId!,
        smsCode: _otp,
      );
    } else {
      // Sync the OTP to the model's controller for forgot password
      model.otpReset.text = _otp;

      // Navigate to the new password screen.
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              FirebaseNewPasswordScreen(email: widget.email, otp: _otp),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<AuthViewModel>(
      autoDispose: false,
      onModelReady: (model) {
        model.errorMessage = null;
        if (widget.isMfa &&
            widget.mfaResolver != null &&
            widget.mfaHint != null) {
          model.sendMfaSms(
            resolver: widget.mfaResolver!,
            hint: widget.mfaHint!,
          );
        }
      },
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.darkText),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 40.h),
                  Text(
                    widget.isMfa
                        ? 'Two-factor authentication'
                        : widget.isAccountVerification
                        ? 'Verify your account'
                        : 'Enter verification code',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  RichText(
                    text: TextSpan(
                      text: widget.isMfa
                          ? 'A code was sent to '
                          : widget.isAccountVerification
                          ? 'We sent a verification code to '
                          : 'We sent a code to ',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.mutedText,
                        fontWeight: FontWeight.w400,
                      ),
                      children: [
                        TextSpan(
                          text: _maskEmail(widget.email),
                          style: const TextStyle(
                            color: AppColors.darkText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 40.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) => _buildOtpBox(index)),
                  ),
                  if (model.errorMessage != null &&
                      model.errorMessage!.isNotEmpty) ...[
                    SizedBox(height: 24.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD9E2),
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(color: Colors.red.withOpacity(0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Color(0xFF8B0000),
                            size: 20,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              model.errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFF8B0000),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 60.h),
                  Center(
                    child: TextButton(
                      onPressed: _timerSeconds == 0
                          ? () {
                              if (widget.isMfa) {
                                model.sendMfaSms(
                                  resolver: widget.mfaResolver!,
                                  hint: widget.mfaHint!,
                                );
                              } else if (widget.isAccountVerification) {
                                model.processSendSignupOtp(email: widget.email);
                              } else if (widget.isPasswordReset) {
                                model.processSendResetEmailOtp(
                                  email: widget.email,
                                );
                              } else {
                                model.processResendVerifyEmail(
                                  emailVal: widget.email,
                                );
                              }
                              _startTimer();
                            }
                          : null,
                      child: Text(
                        _timerSeconds > 0
                            ? 'Resend Code (${_timerSeconds}s)'
                            : 'Resend Code',
                        style: TextStyle(
                          color: _timerSeconds > 0
                              ? AppColors.mutedText
                              : AppColors.fertilebutton,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      title: 'Verify',
                      onPressed: () => _handleVerify(model),
                      loading: model.isLoading,
                      disabled: _otp.length != 6,
                      buttonBgColor: AppColors.fertilebutton,
                      fontSize: 16.sp,
                      radius: 12.r,
                    ),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOtpBox(int index) {
    return Container(
      width: 48.w,
      height: 56.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: _focusNodes[index].hasFocus
            ? [
                BoxShadow(
                  color: AppColors.fertilebutton.withOpacity(0.15),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: TextFormField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: TextStyle(
          fontSize: 20.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          counterText: "",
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
              width: 2,
            ),
          ),
        ),
        onChanged: (value) {
          if (value.isEmpty) {
            setState(() {});
            return;
          }

          if (value.length > 1) {
            // Handle Pasting (if user pastes a full code into one box)
            String pasted = value.trim();
            if (pasted.length > 6) pasted = pasted.substring(0, 6);

            for (int i = 0; i < pasted.length && (index + i) < 6; i++) {
              _controllers[index + i].text = pasted[i];
            }
            // Focus the next empty box or the last one
            int nextFocus = (index + pasted.length) < 6
                ? (index + pasted.length)
                : 5;
            _focusNodes[nextFocus].requestFocus();
          } else {
            if (index < 5) {
              _focusNodes[index + 1].requestFocus();
            }
          }
          setState(() {});
        },
      ),
    );
  }
}
