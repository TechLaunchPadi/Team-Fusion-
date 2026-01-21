import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/model/period_log.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class LogPeriodView extends StatelessWidget {
  const LogPeriodView({super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = context.watch<AppLocalizations>();
    return BaseView<FertilityViewModel>(
      autoDispose: false,
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: _buildAppBar(context, localizations),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDateSection(context, model, localizations),
                SizedBox(height: 24.h),
                _buildIntensitySection(model, localizations),
                SizedBox(height: 24.h),
                _buildNotesSection(model, localizations),
                SizedBox(height: 24.h),
                _buildPreviousPeriodsList(model, localizations),
                SizedBox(height: 30.h),
              ],
            ),
          ),
          bottomNavigationBar: Padding(
            padding: EdgeInsets.all(20.w),
            child: SizedBox(
              height: 50.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () async {
                  await model.addPeriodLog();
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  localizations.translate("save_log"),
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  AppBar _buildAppBar(BuildContext context, AppLocalizations localizations) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        localizations.translate('log_period'),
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
    );
  }

  Widget _buildDateSection(
    BuildContext context,
    FertilityViewModel model,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.translate('start_date'),
          style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
        ),
        SizedBox(height: 8.h),
        _buildDatePickerField(context, model.selectedPeriodStartDate, (date) {
          model.selectedPeriodStartDate = date;
          model.notifyListeners();
        }),
        SizedBox(height: 16.h),
        Text(
          localizations.translate('end_date_optional'),
          style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
        ),
        SizedBox(height: 8.h),
        _buildDatePickerField(
          context,
          model.selectedPeriodEndDate,
          (date) {
            model.selectedPeriodEndDate = date;
            model.notifyListeners();
          },
          hint: localizations.translate('select_end_date'),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(
    BuildContext context,
    DateTime? date,
    Function(DateTime) onSelect, {
    String? hint,
  }) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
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
              date != null
                  ? DateFormat('MMM d, yyyy').format(date)
                  : (hint ?? ''),
              style: TextStyle(
                color: date != null ? AppColors.darkText : AppColors.mutedText,
                fontSize: 14.sp,
              ),
            ),
            Icon(Iconsax.calendar_1, color: AppColors.mutedText, size: 20.sp),
          ],
        ),
      ),
    );
  }

  Widget _buildIntensitySection(
    FertilityViewModel model,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.translate('flow_intensity'),
          style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
        ),
        SizedBox(height: 12.h),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          mainAxisSpacing: 12.w,
          crossAxisSpacing: 12.w,
          children: [
            _buildIntensityCard(
              model,
              FlowIntensity.spotting,
              localizations.translate('intensity_spotting'),
              1,
            ),
            _buildIntensityCard(
              model,
              FlowIntensity.light,
              localizations.translate('light'),
              2,
            ),
            _buildIntensityCard(
              model,
              FlowIntensity.medium,
              localizations.translate('medium'),
              3,
            ),
            _buildIntensityCard(
              model,
              FlowIntensity.heavy,
              localizations.translate('heavy'),
              4,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIntensityCard(
    FertilityViewModel model,
    FlowIntensity intensity,
    String label,
    int dots,
  ) {
    final isSelected = model.selectedIntensities.contains(intensity);
    return GestureDetector(
      onTap: () {
        model.toggleIntensity(intensity);
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFDF2F8), // Light pink bg
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? const Color(0xFFE84279) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                dots,
                (index) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Container(
                    width: 6.w,
                    height: 6.w,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE84279), // Dark pink dots
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(color: AppColors.darkText, fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesSection(
    FertilityViewModel model,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.translate('notes_optional'),
          style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: model.periodNotes,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: localizations.translate('add_notes_hint'),
            hintStyle: TextStyle(color: AppColors.mutedText, fontSize: 13.sp),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: AppColors.fertilebutton.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPreviousPeriodsList(
    FertilityViewModel model,
    AppLocalizations localizations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.translate('previous_periods'),
          style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
        ),
        SizedBox(height: 12.h),
        ...model.periodLogs.map(
          (log) => Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${DateFormat('MMM d').format(log.startDate)} - ${log.endDate != null ? DateFormat('MMM d, yyyy').format(log.endDate!) : localizations.translate('ongoing')}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      '${log.intensities.map((i) => localizations.translate(i.name)).join(', ')} • ${log.endDate != null ? log.endDate!.difference(log.startDate).inDays + 1 : 1} ${localizations.translate('days')}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    _buildActionButton(
                      Icons.edit,
                      const Color(0xFF4AC29A),
                      () {},
                    ), // Edit functionality could be added later
                    SizedBox(width: 8.w),
                    _buildActionButton(
                      Icons.delete,
                      const Color(0xFFFF6B6B),
                      () => model.deletePeriodLog(log.id!),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (model.periodLogs.isEmpty)
          Center(
            child: Padding(
              padding: EdgeInsets.all(20.h),
              child: Text(
                localizations.translate("no_logs_yet"),
                style: TextStyle(color: AppColors.mutedText),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(icon, size: 16.sp, color: Colors.white),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}
