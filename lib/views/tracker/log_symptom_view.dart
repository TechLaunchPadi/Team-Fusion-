import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/model/symptom_log.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';

class LogSymptomView extends StatelessWidget {
  const LogSymptomView({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                color: Colors.black,
                size: 20,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Log Symptoms',
              style: TextStyle(
                color: Colors.black,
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
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Start Date',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.darkText,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildDatePickerField(
                        context,
                        model.selectedSymptomDate,
                        (date) {
                          model.selectedSymptomDate = date;
                          model.notifyListeners();
                        },
                      ),
                      SizedBox(height: 24.h),
                      Text(
                        'Select Symptoms',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildSymptomsList(model),
                    ],
                  ),
                ),
              ),
              // Bottom bar with count and save button
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFF334155),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          '${model.selectedSymptoms.length} symptoms selected',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: model.selectedSymptoms.isEmpty
                            ? null
                            : () async {
                                await model.addSymptomLog();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Symptoms logged successfully',
                                      ),
                                    ),
                                  );
                                  Navigator.pop(context);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: model.selectedSymptoms.isEmpty
                              ? Colors.grey[300]
                              : AppColors.fertilebutton,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        child: Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: model.selectedSymptoms.isEmpty
                                ? Colors.grey[600]
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    DateTime date,
    Function(DateTime) onSelect,
  ) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null) {
          onSelect(picked);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.fertilebutton.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMM d, yyyy').format(date),
              style: TextStyle(color: AppColors.darkText, fontSize: 14.sp),
            ),
            Icon(Iconsax.calendar_1, color: AppColors.mutedText, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomsList(FertilityViewModel model) {
    final symptomData = [
      {'type': SymptomType.acne, 'label': 'Acne'},
      {'type': SymptomType.fatigue, 'label': 'Fatigue'},
      {'type': SymptomType.backache, 'label': 'Backache'},
      {'type': SymptomType.cramps, 'label': 'Cramps'},
      {'type': SymptomType.headache, 'label': 'Headache'},
      {'type': SymptomType.bloating, 'label': 'Bloating'},
      {'type': SymptomType.tenderness, 'label': 'Tenderness'},
      {'type': SymptomType.nausea, 'label': 'Nausea'},
      {'type': SymptomType.spotting, 'label': 'Spotting'},
      {'type': SymptomType.moodSwings, 'label': 'Mood Swings'},
    ];

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: symptomData.length,
      separatorBuilder: (c, i) => SizedBox(height: 12.h),
      itemBuilder: (context, index) {
        final data = symptomData[index];
        final symptomType = data['type'] as SymptomType;
        final label = data['label'] as String;
        final isSelected = model.selectedSymptoms.contains(symptomType);

        return GestureDetector(
          onTap: () => model.toggleSymptom(symptomType),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF6D597A)
                    : AppColors.inputSideColor.withOpacity(0.5),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF6D597A) : Colors.white,
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF6D597A)
                          : AppColors.inputSideColor.withOpacity(0.5),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
                SizedBox(width: 16.w),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.darkText,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
