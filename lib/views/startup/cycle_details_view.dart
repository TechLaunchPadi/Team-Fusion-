import 'package:fertility_tracker/controller/fertility_vm.dart'; // Changed VM
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/startup/permissions_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class CycleDetailsView extends StatelessWidget {
  const CycleDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = context.watch<AppLocalizations>();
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
              localizations.translate('your_cycle_details'),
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
                _buildLabel(localizations.translate('lmp_label')),
                Text(
                  localizations.translate('lmp_question'),
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildDatePicker(context, model),
                SizedBox(height: 32.h),
                _buildLabel(localizations.translate('avg_cycle_label')),
                Text(
                  localizations.translate('avg_cycle_question'),
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildTextField(
                  model,
                  controller: model.cycleLengthController, // Updated controller
                  hint: localizations.translate('cycle_length_hint'),
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 32.h),
                _buildLabel(localizations.translate('period_length_label')),
                Text(
                  localizations.translate('period_length_question'),
                  style: TextStyle(color: AppColors.mutedText, fontSize: 14.sp),
                ),
                SizedBox(height: 12.h),
                _buildTextField(
                  model,
                  controller:
                      model.periodLengthController, // Updated controller
                  hint: localizations.translate('period_length_hint'),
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
                          _buildLabel(
                            localizations.translate('irregular_cycle_label'),
                          ),
                          Text(
                            localizations.translate('irregular_cycle_desc'),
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
                  onPressed:
                      (model.lmpDateController.text.isNotEmpty &&
                          model.cycleLengthController.text.isNotEmpty &&
                          model.periodLengthController.text.isNotEmpty)
                      ? () async {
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
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (model.lmpDateController.text.isNotEmpty &&
                            model.cycleLengthController.text.isNotEmpty &&
                            model.periodLengthController.text.isNotEmpty)
                        ? AppColors.primaryTeal
                        : AppColors.buttonDisabled,
                    foregroundColor:
                        (model.lmpDateController.text.isNotEmpty &&
                            model.cycleLengthController.text.isNotEmpty &&
                            model.periodLengthController.text.isNotEmpty)
                        ? Colors.white
                        : AppColors.mutedText,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    localizations.translate('continue'),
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
        suffixIcon: const Icon(Iconsax.calendar_1, size: 20),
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
