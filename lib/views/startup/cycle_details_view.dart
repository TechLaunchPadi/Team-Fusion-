import 'package:fertility_tracker/controller/fertility_vm.dart'; // Changed VM
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/startup/permissions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class CycleDetailsView extends StatelessWidget {
  const CycleDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      // Changed VM
      onModelReady: (model) {
        model.lmpDateController.clear();
        model.cycleLengthController.clear();
        model.periodLengthController.clear();
        model.irregularCycle = false;
      },
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Text(
              'Your Cycle Details',
              style: TextStyle(
                color: const Color(0xFF4A342E), // Browner text from screenshot
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Last Menstrual Period (LMP)'),
                Text(
                  'When did your last period start?',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildDatePicker(context, model),
                SizedBox(height: 32.h),
                _buildLabel('Average Cycle Length'),
                Text(
                  'How many days typically pass between periods?',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildTextField(
                  model,
                  controller: model.cycleLengthController, // Updated controller
                  hint: 'Enter cycle length (days)',
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 32.h),
                _buildLabel('Period Length'),
                Text(
                  'How many days does your period usually last?',
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildTextField(
                  model,
                  controller:
                      model.periodLengthController, // Updated controller
                  hint: 'Enter period length (days)',
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 32.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Irregular Cycle?'),
                          Text(
                            'My cycle length varies significantly month-to-month.',
                            style: TextStyle(
                              color: AppColors.mutedText,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: model.irregularCycle,
                      onChanged: (val) {
                        model.irregularCycle = val;
                        model.notifyListeners();
                      },
                      activeThumbColor: const Color(
                        0xFFBF6741,
                      ), // Onboarding Card color or similar warm tone
                      activeTrackColor: const Color(
                        0xFFBF6741,
                      ).withOpacity(0.5),
                    ),
                  ],
                ),
                SizedBox(height: 60.h),
                ElevatedButton(
                  onPressed: () async {
                    if (model.lmpDateController.text.isNotEmpty &&
                        model.cycleLengthController.text.isNotEmpty &&
                        model.periodLengthController.text.isNotEmpty) {
                      await model.saveCycleDetails();
                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const PermissionsView(),
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (model.lmpDateController.text.isNotEmpty &&
                            model.cycleLengthController.text.isNotEmpty &&
                            model.periodLengthController.text.isNotEmpty)
                        ? const Color(
                            0xFFC7B2A8,
                          ) // Warm brownish grey from screenshot
                        : AppColors.buttonDisabled,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.darkText,
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context, FertilityViewModel model) {
    return TextFormField(
      controller: model.lmpDateController, // Updated controller
      readOnly: true,
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.primaryTeal,
                  onPrimary: Colors.white,
                  onSurface: AppColors.darkText,
                ),
              ),
              child: child!,
            );
          },
        );
        if (pickedDate != null) {
          String formattedDate = DateFormat('MM/dd/yyyy').format(pickedDate);
          model.lmpDateController.text = formattedDate;
          model.notifyListeners();
        }
      },
      decoration: InputDecoration(
        hintText: 'mm/dd/yyyy',
        hintStyle: TextStyle(color: AppColors.mutedText.withOpacity(0.5)),
        suffixIcon: const Icon(Iconsax.calendar, size: 20),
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
            color: AppColors.primaryTeal,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    FertilityViewModel model, {
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      onChanged: (_) => model.notifyListeners(),
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: AppColors.mutedText.withOpacity(0.5)),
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
            color: AppColors.primaryTeal,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
