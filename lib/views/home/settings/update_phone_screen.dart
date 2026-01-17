import 'package:fertility_tracker/controller/auth_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/utils/button.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UpdatePhoneScreen extends StatefulWidget {
  const UpdatePhoneScreen({super.key});

  @override
  State<UpdatePhoneScreen> createState() => _UpdatePhoneScreenState();
}

class _UpdatePhoneScreenState extends State<UpdatePhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<AuthViewModel>(
      autoDispose: false,
      onModelReady: (model) => _phoneController.text =
          model.cache.getStringPreference('phone_number') ?? '',
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: AppColors.darkText,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Update your phone number',
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
          ),
          body: Padding(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Phone Number',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 16.h,
                    ),
                    suffixIcon: _phoneController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.cancel,
                              color: Colors.grey.withOpacity(0.5),
                              size: 20.sp,
                            ),
                            onPressed: () =>
                                setState(() => _phoneController.clear()),
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.inputSideColor.withOpacity(0.5),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(
                        color: AppColors.inputSideColor.withOpacity(0.5),
                      ),
                    ),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
                const Spacer(),
                AppButton(
                  title: 'Next',
                  buttonBgColor: const Color(0xFF4CB087),
                  onPressed: () async {
                    await model.updatePhoneInfo(_phoneController.text.trim());
                    if (mounted) {
                      Navigator.pop(context); // Pop to Account
                      Navigator.pop(context); // Pop to Profile
                    }
                  },
                ),
                SizedBox(height: 12.h),
                AppButton(
                  title: 'Remove Phone Number',
                  buttonType: ButtonType.outline,
                  buttonTextColor: AppColors.darkText,
                  border: Border.all(color: AppColors.darkText),
                  onPressed: () {
                    model.cache.removePreference('phone_number');
                    Navigator.pop(context); // Pop to Account
                    Navigator.pop(context); // Pop to Profile
                  },
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }
}
