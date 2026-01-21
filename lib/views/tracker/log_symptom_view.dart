import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/model/symptom_log.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:fertility_tracker/provider/app_localization.dart';

class LogSymptomView extends StatelessWidget {
  final bool isSelectionOnly;
  const LogSymptomView({super.key, this.isSelectionOnly = false});

  @override
  Widget build(BuildContext context) {
    final localizations = context.watch<AppLocalizations>();
    return BaseView<FertilityViewModel>(
      autoDispose: false,
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: AppColors.backgroundColor,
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
              localizations.translate('log_symptoms'),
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
                        localizations.translate('start_date'),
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
                        localizations.translate('select_symptoms'),
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.darkText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      _buildSymptomsList(context, model),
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
                          '${model.selectedSymptoms.length} ${localizations.translate('symptoms_selected')}',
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
                                if (isSelectionOnly) {
                                  Navigator.pop(context);
                                  return;
                                }
                                await model.addSymptomLog();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        localizations.translate(
                                          'symptoms_logged',
                                        ),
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
                          isSelectionOnly
                              ? localizations.translate('done')
                              : localizations.translate('save'),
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

  Widget _buildSymptomsList(BuildContext context, FertilityViewModel model) {
    final localizations = context.watch<AppLocalizations>();
    final symptomData = [
      {'type': SymptomType.acne, 'label': localizations.translate('acne')},
      {
        'type': SymptomType.fatigue,
        'label': localizations.translate('fatigue'),
      },
      {
        'type': SymptomType.backache,
        'label': localizations.translate('backache'),
      },
      {'type': SymptomType.cramps, 'label': localizations.translate('cramps')},
      {
        'type': SymptomType.headache,
        'label': localizations.translate('headache'),
      },
      {
        'type': SymptomType.bloating,
        'label': localizations.translate('bloating'),
      },
      {
        'type': SymptomType.tenderness,
        'label': localizations.translate('tenderness'),
      },
      {'type': SymptomType.nausea, 'label': localizations.translate('nausea')},
      {
        'type': SymptomType.spotting,
        'label': localizations.translate('spotting'),
      },
      {
        'type': SymptomType.moodSwings,
        'label': localizations.translate('mood_swings'),
      },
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
                color: isSelected ? const Color(0xFF6D597A) : Color(0xffF1E3DB),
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
                          : Color(0xffF1E3DB),
                      width: 1,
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
