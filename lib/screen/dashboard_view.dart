import 'package:dotted_border/dotted_border.dart';
import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/provider/app_localization.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/fertility_service.dart';
import 'package:flutter/scheduler.dart';

import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fertility_tracker/views/tracker/log_period_view.dart';
import 'package:fertility_tracker/views/tracker/log_mood_view.dart';
import 'package:fertility_tracker/views/tracker/log_symptom_view.dart';
import 'package:fertility_tracker/views/tracker/voice_log_view.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';
import 'package:fertility_tracker/controller/auth_vm.dart';

class DashboardView extends StatelessWidget {
  final AppLocalizations localizations;
  const DashboardView({super.key, required this.localizations});

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      autoDispose: false,
      onModelReady: (model) =>
          SchedulerBinding.instance.addPostFrameCallback((_) => model.init()),
      builder: (context, model, child) {
        final String dateStr = DateFormat(
          'EEEE, MMMM d, yyyy',
        ).format(DateTime.now());

        if (model.isFetchingData) {
          return _buildSkeleton();
        }

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Consumer<AuthViewModel>(
                builder: (context, authModel, child) {
                  final String name =
                      authModel.cache.getStringPreference('first_name') ??
                      'User';
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${localizations.translate('hi')} $name',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkText,
                            ),
                          ),
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              SizedBox(height: 24.h),

              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Color(0xffF2723B),
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.translate('current_cycle'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${localizations.translate('Day')} ${model.currentDay}',
                            style: TextStyle(
                              fontSize: 36.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            '${model.cycleDetails?.averageCycleLength ?? 28}-${localizations.translate('day')} ${localizations.translate('average_cycle')}',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 90.w,
                      height: 90.w,
                      decoration: BoxDecoration(
                        color: Color(0xFFF58E62),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/flower.png',
                          width: 30.w,
                          height: 30.h,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.spa, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Cycle Predictions
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/zig.png',
                          width: 24.w,
                          height: 24.h,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          localizations.translate('cycle_predictions'),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    if (model.nextPeriod != null)
                      _buildPredictionCard(
                        localizations.translate('next_period'),
                        localizations.translate('expected_arrival'),
                        DateFormat('MMM d, yyyy').format(model.nextPeriod!),
                        'in ${model.nextPeriod!.difference(DateTime.now()).inDays} ${localizations.translate('days')}',
                        const Color(0xFFFDF2F8),
                        const Color(0xFFE84279),
                        Image.asset(
                          'assets/images/next.png',
                          color: Colors.white,
                          width: 20.sp,
                          height: 20.h,
                        ),
                      ),

                    SizedBox(height: 12.h),
                    if (model.fertileWindow != null &&
                        model.fertileWindow!.isNotEmpty)
                      _buildPredictionCard(
                        localizations.translate('fertile_window'),
                        localizations.translate('conception_chance'),
                        _formatDateRange(
                          model.fertileWindow![0],
                          model.fertileWindow![1],
                        ),
                        '',
                        const Color(0xFFACDFCD),
                        const Color(0xFF00C950),
                        Image.asset(
                          'assets/images/hert.png',
                          color: Colors.white,
                          width: 20.sp,
                          height: 20.h,
                        ),
                      ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Quick Actions
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/thun.png',
                          width: 23.w,
                          height: 23.h,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          localizations.translate('quick_actions'),
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 16.w,
                      crossAxisSpacing: 16.w,
                      childAspectRatio: 1.1,
                      children: [
                        _buildQuickAction(
                          localizations.translate('Period'),
                          'assets/images/period.png',
                          const Color(0xFF6D597A),
                          () => _showPeriodLogDialog(context, model),
                        ),
                        _buildQuickAction(
                          localizations.translate('symptoms'),
                          'assets/images/test.png',
                          const Color(0xFF355070),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LogSymptomView(),
                            ),
                          ),
                        ),
                        _buildQuickAction(
                          localizations.translate('voice'),
                          'assets/images/record.png',
                          const Color(0xFFB56576),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const VoiceLogView(),
                            ),
                          ),
                        ),
                        _buildQuickAction(
                          localizations.translate('mood'),
                          'assets/images/canl.png',
                          const Color(0xFF457B9D),
                          () => _showMoodLogDialog(context, model),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Gender Timing
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/baby.png',
                              width: 23.w,
                              height: 23.h,
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              localizations.translate('gender_timing'),
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkText,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            model.setCalendarMode(1);
                            model.setTabIndex(1);
                          },
                          child: Text(
                            localizations.translate('view_calendar'),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFFE86D2A),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    if (model.girlDays != null && model.boyDays != null)
                      Row(
                        children: [
                          Expanded(
                            child: _buildGenderCard(
                              localizations.translate('girl_days'),
                              _formatDateRange(
                                model.girlDays![0],
                                model.girlDays![1],
                              ),
                              localizations.translate('3_days_ovulation'),
                              const Color(0xFFF47CC0),
                              const Color(0xFF861043),
                              const Color(0xFF861043),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _buildGenderCard(
                              localizations.translate('boy_days'),
                              _formatDateRange(
                                model.boyDays![0],
                                model.boyDays![1],
                              ),
                              localizations.translate('ovulation_day_plus_1'),
                              const Color(0xFF4176EC),
                              const Color(0xFFEFF6FF),
                              const Color(0xFFDBEAFE),
                            ),
                          ),
                        ],
                      ),
                    SizedBox(height: 12.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF99A1AF),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning,
                            size: 14,
                            color: Colors.yellow,
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(
                              localizations.translate('shettles_disclaimer'),
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: const Color(0xFFFFFFFF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 24.h),

              // Mini Calendar Mockup
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: AppColors.inputSideColor.withOpacity(0.5),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(DateTime.now()),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.sp,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            model.setCalendarMode(0);
                            model.setTabIndex(1);
                          },
                          child: Text(
                            localizations.translate('view_all'),
                            style: TextStyle(
                              color: Color(0xffE7662E),
                              fontSize: 11.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemCount:
                          (DateTime(
                                DateTime.now().year,
                                DateTime.now().month,
                                1,
                              ).weekday %
                              7) +
                          DateTime(
                            DateTime.now().year,
                            DateTime.now().month + 1,
                            0,
                          ).day,
                      itemBuilder: (context, index) {
                        final now = DateTime.now();
                        final firstDayOfMonth = DateTime(
                          now.year,
                          now.month,
                          1,
                        );
                        final startingWeekday =
                            firstDayOfMonth.weekday % 7; // 0 = Sunday

                        if (index < startingWeekday) {
                          return const SizedBox.shrink();
                        }

                        final dayOfMonth = index - startingWeekday + 1;
                        final cellDate = DateTime(
                          now.year,
                          now.month,
                          dayOfMonth,
                        );

                        // Use centralized service logic
                        CalendarDayStatus status = CalendarDayStatus.none;
                        if (model.cycleDetails != null) {
                          status = getIt<FertilityService>().getDayStatus(
                            cellDate,
                            model.cycleDetails!,
                            logs: model.periodLogs,
                          );
                        }

                        // Calculate status booleans for _buildCalendarDay
                        bool isToday =
                            cellDate.year == now.year &&
                            cellDate.month == now.month &&
                            cellDate.day == now.day;

                        // Map status to booleans
                        bool isPeriod = status == CalendarDayStatus.period;
                        bool isOvulation =
                            status == CalendarDayStatus.ovulation;
                        bool isFertile =
                            status == CalendarDayStatus.fertile ||
                            status == CalendarDayStatus.girl ||
                            status == CalendarDayStatus.boy;
                        bool isGirl = status == CalendarDayStatus.girl;
                        bool isBoy = status == CalendarDayStatus.boy;

                        return _buildCalendarDay(
                          dayOfMonth,
                          isToday,
                          isOvulation,
                          isFertile,
                          isPeriod,
                          index,
                          isGirl: isGirl,
                          isBoy: isBoy,
                        );
                      },
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        _buildLegendItem(
                          localizations.translate('fertile'),
                          const Color(0xFF00C950),
                        ),
                        SizedBox(width: 8.w),
                        _buildLegendItem(
                          localizations.translate('ovulation'),
                          const Color(0xFF00C950),
                          isDashed: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 24.h),

              // Recent Activity
              Text(
                localizations.translate('recent_activity'),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
              SizedBox(height: 16.h),
              // Dynamic Recent Activity from Logs
              ..._buildRecentActivityItems(model),
              if (model.moodLogs.isEmpty &&
                  model.periodLogs.isEmpty &&
                  model.symptomLogs.isEmpty)
                Text(
                  localizations.translate('no_recent_activity'),
                  style: TextStyle(color: AppColors.mutedText, fontSize: 13.sp),
                ),

              SizedBox(height: 40.h),
            ],
          ),
        );
      },
    );
  }

  String _formatDateRange(DateTime start, DateTime end) {
    if (start.month == end.month) {
      return '${DateFormat('MMM d').format(start)} - ${DateFormat('d').format(end)}';
    } else {
      return '${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}';
    }
  }

  Widget _buildPredictionCard(
    String title,
    String subtitle,
    String date,
    String days,
    Color bg,
    Color color,
    Image icon,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: icon,
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12.sp, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                date,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              if (days.isNotEmpty)
                Text(
                  days,
                  style: TextStyle(fontSize: 11.sp, color: AppColors.mutedText),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    String title,
    String imagePath,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.inputSideColor.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50.w,
              height: 50.w,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1D2),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Image.asset(
                  imagePath,
                  color: const Color(0xFFE86D2A),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              title,
              style: TextStyle(fontSize: 12.sp, color: AppColors.mutedText),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderCard(
    String title,
    String dates,
    String sub,
    Color bg,
    Color color,
    Color subColor,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                title == 'Girl Days' ? Iconsax.woman : Iconsax.man,
                color: color,
                size: 14,
              ),
              SizedBox(width: 4.w),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            dates,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          Text(
            sub,
            style: TextStyle(fontSize: 10.sp, color: subColor),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarDay(
    int day,
    bool isToday,
    bool isOvulation,
    bool isFertile,
    bool isPeriod,
    int index, {
    bool isGirl = false,
    bool isBoy = false,
  }) {
    Color? bgColor;
    Color txColor = AppColors.darkText;

    if (isToday) {
      bgColor = const Color(0xFF101828); // Dark Slate
      txColor = Colors.white;
    } else if (isOvulation) {
      txColor = const Color(0xFF00C950); // Green text
    } else if (isFertile) {
      txColor = const Color(0xFF00C950); // Green text
    }

    Widget content = Center(
      child: Text(
        '$day',
        style: TextStyle(
          fontSize: 11.sp,
          color: txColor,
          fontWeight: (isOvulation || isToday)
              ? FontWeight.bold
              : FontWeight.normal,
        ),
      ),
    );

    if (isToday) {
      return Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: content,
      );
    }

    if (isOvulation) {
      return DottedBorder(
        color: const Color(0xFF00C950),
        strokeWidth: 1.5,
        dashPattern: const [4, 3],
        borderType: BorderType.RRect,
        radius: Radius.circular(8.r),
        padding: EdgeInsets.zero,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          child: content,
        ),
      );
    }

    return Container(alignment: Alignment.center, child: content);
  }

  Widget _buildLegendItem(String label, Color color, {bool isDashed = false}) {
    return Row(
      children: [
        if (isDashed)
          DottedBorder(
            color: color,
            strokeWidth: 1,
            dashPattern: const [2, 2],
            borderType: BorderType.Circle,
            padding: EdgeInsets.zero,
            child: Container(width: 8, height: 8, color: Colors.transparent),
          )
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(3.r),
            ),
          ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(fontSize: 9.sp, color: AppColors.mutedText),
        ),
      ],
    );
  }

  Widget _buildActivityItem(
    String title,
    String sub,
    String date,
    String time,
    Widget leading,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.inputSideColor.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          leading,
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkText,
                  ),
                ),
                Text(
                  sub,
                  style: TextStyle(fontSize: 12.sp, color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                date,
                style: TextStyle(fontSize: 11.sp, color: AppColors.mutedText),
              ),
              Text(
                time,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.mutedText.withOpacity(0.7),
                ),
              ),
            ],
          ),
          SizedBox(width: 4.w),
          const Icon(Icons.chevron_right, size: 16, color: AppColors.mutedText),
        ],
      ),
    );
  }

  List<Widget> _buildRecentActivityItems(FertilityViewModel model) {
    // Combine all logs with their dates for sorting
    List<MapEntry<DateTime, Widget>> allActivities = [];

    // Add symptom logs
    for (var log in model.symptomLogs.take(5)) {
      final symptomNames = log.symptoms
          .map((s) => localizations.translate(s.name))
          .join(', ');
      allActivities.add(
        MapEntry(
          log.createdAt,
          _buildActivityItem(
            localizations.translate('logged_symptoms'),
            symptomNames,
            DateFormat('MMM d').format(log.createdAt),
            DateFormat('h:mm a').format(log.createdAt),
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1D2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Image.asset(
                "assets/images/test.png",
                height: 20.h,
                width: 20.w,
                color: const Color(0xFFE86D2A),
              ),
            ),
          ),
        ),
      );
    }

    // Add mood logs
    for (var log in model.moodLogs.take(5)) {
      final moodNames = log.moods
          .map((m) => localizations.translate(m.name))
          .join(', ');

      allActivities.add(
        MapEntry(
          log.createdAt,
          _buildActivityItem(
            localizations.translate('logged_mood'),
            moodNames,
            DateFormat('MMM d').format(log.createdAt),
            DateFormat('h:mm a').format(log.createdAt),
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1D2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Image.asset(
                "assets/images/canl.png",
                height: 20.h,
                width: 20.w,
                color: const Color(0xFFE86D2A),
              ),
            ),
          ),
        ),
      );
    }

    // Add voice logs
    for (var log in model.voiceLogs.take(5)) {
      allActivities.add(
        MapEntry(
          log.createdAt,
          _buildActivityItem(
            localizations.translate('voice_note'),
            log.transcription,
            DateFormat('MMM d').format(log.createdAt),
            DateFormat('h:mm a').format(log.createdAt),
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1D2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Image.asset(
                'assets/images/record.png',
                color: const Color(0xFFE86D2A),
                width: 20.sp,
                height: 20.h,
              ),
            ),
          ),
        ),
      );
    }

    // Add period logs
    for (var log in model.periodLogs.take(5)) {
      final intensityNames = log.intensities
          .map(
            (i) => localizations.translate(
              i.name == 'spotting' ? 'intensity_spotting' : i.name,
            ),
          )
          .join(', ');
      allActivities.add(
        MapEntry(
          log.createdAt,
          _buildActivityItem(
            localizations.translate('logged_period'),
            intensityNames,
            DateFormat('MMM d').format(log.createdAt),
            DateFormat('h:mm a').format(log.createdAt),
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE1D2),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Image.asset(
                "assets/images/period.png",
                height: 20.h,
                width: 20.w,
                color: const Color(0xFFE86D2A),
              ),
            ),
          ),
        ),
      );
    }

    // Sort by date (most recent first)
    allActivities.sort((a, b) => b.key.compareTo(a.key));

    // Return top 5 activities
    return allActivities.take(5).map((e) => e.value).toList();
  }

  void _showPeriodLogDialog(BuildContext context, FertilityViewModel model) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogPeriodView()),
    );
  }

  void _showMoodLogDialog(BuildContext context, FertilityViewModel model) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LogMoodView()),
    );
  }

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
      child: Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Skeleton
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 150.w,
                      height: 24.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      width: 200.w,
                      height: 14.h,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Current Cycle Card Skeleton
            Container(
              width: double.infinity,
              height: 120.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
            SizedBox(height: 24.h),

            // Predictions Skeleton
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 150.w,
                        height: 20.h,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    width: double.infinity,
                    height: 60.h,
                    color: Colors.white,
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    height: 60.h,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Quick Actions Skeleton
            Container(
              height: 200.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
