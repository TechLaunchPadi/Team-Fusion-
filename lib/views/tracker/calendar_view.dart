import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/service/fertility_service.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:fertility_tracker/views/tracker/log_mood_view.dart';
import 'package:fertility_tracker/views/tracker/log_symptom_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class CalendarView extends StatefulWidget {
  const CalendarView({super.key});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime? _selectedCalendarDate;
  final FertilityService _service = getIt<FertilityService>();

  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      builder: (context, model, child) {
        final now = DateTime.now();
        final startOfYear = DateTime(now.year, 1, 1);
        final months = List.generate(24, (index) {
          return DateTime(startOfYear.year, startOfYear.month + index, 1);
        });

        return Column(
          children: [
            // AppBar-like Title
            Padding(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              child: Text(
                'Calendar',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkText,
                ),
              ),
            ),
            // Fixed Weekday headers
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                    .map(
                      (day) => SizedBox(
                        width: 40.w,
                        child: Center(
                          child: Text(
                            day,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            SizedBox(height: 8.h),
            _buildLegend(),
            SizedBox(height: 8.h),
            Divider(
              height: 1,
              color: AppColors.inputSideColor.withOpacity(0.5),
            ),
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: months.length,
                    itemBuilder: (context, index) {
                      final monthDate = months[index];
                      return _buildMonthCalendar(monthDate, model);
                    },
                  ),
                  if (_selectedCalendarDate != null)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _buildDateDetailPanel(model),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateDetailPanel(FertilityViewModel model) {
    final date = _selectedCalendarDate!;
    String eventName = "Normal Day";
    String description = "No significant events predicted";
    Color themeColor = AppColors.mutedText;

    if (model.cycleDetails != null) {
      final status = _service.getDayStatus(
        date,
        model.cycleDetails!,
        logs: model.periodLogs,
      );

      switch (status) {
        case CalendarDayStatus.ovulation:
          eventName = "Ovulation Day";
          description = "Highest chance of conception today";
          themeColor = const Color(0xFFFF8904);
          break;
        case CalendarDayStatus.girl:
          eventName = "Girl Conception Window";
          description = "Optimal timing for conceiving a girl";
          themeColor = const Color(0xFFF47CC0);
          break;
        case CalendarDayStatus.boy:
          eventName = "Boy Conception Window";
          description = "Optimal timing for conceiving a boy";
          themeColor = const Color(0xFF4176EC);
          break;
        case CalendarDayStatus.period:
          eventName = "Period Day";
          description = "Menstruation phase";
          themeColor = const Color(0xFFE84279);
          break;
        case CalendarDayStatus.fertile:
          eventName = "Fertile Window";
          description = "High chance of conception";
          themeColor = const Color(0xFF00C950);
          break;
        case CalendarDayStatus.none:
          break;
      }
    }

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${DateFormat('MMM d').format(date)} - $eventName",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      description,
                      style: TextStyle(fontSize: 13.sp, color: themeColor),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _selectedCalendarDate = null),
                icon: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 20),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildDetailActionRow(
            "Symptoms",
            "Add any symptoms...",
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LogSymptomView()),
            ),
          ),
          SizedBox(height: 16.h),
          _buildDetailActionRow(
            "Mood",
            "Add any Mood...",
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LogMoodView()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailActionRow(String label, String hint, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        SizedBox(height: 8.h),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hint,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.mutedText.withOpacity(0.5),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppColors.fertilebutton,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 20),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthCalendar(DateTime monthDate, FertilityViewModel model) {
    final daysInMonth = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    final firstDayOfMonth = DateTime(monthDate.year, monthDate.month, 1);
    final startingWeekday = firstDayOfMonth.weekday % 7; // 0 = Sunday

    return Container(
      margin: EdgeInsets.only(bottom: 24.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.inputSideColor.withOpacity(0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Month header
          Text(
            DateFormat('MMMM yyyy').format(monthDate),
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.darkText,
            ),
          ),
          SizedBox(height: 16.h),
          SizedBox(height: 8.h),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: startingWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startingWeekday) {
                return const SizedBox.shrink();
              }

              final day = index - startingWeekday + 1;
              final date = DateTime(monthDate.year, monthDate.month, day);

              return _buildCalendarDay(date, model);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarDay(DateTime date, FertilityViewModel model) {
    final isToday = isSameDay(date, DateTime.now());

    // Default Status
    CalendarDayStatus status = CalendarDayStatus.none;

    if (model.cycleDetails != null) {
      status = _service.getDayStatus(
        date,
        model.cycleDetails!,
        logs: model.periodLogs,
      );
    }

    Color? bgColor;
    Color? textColor = AppColors.darkText;

    // Priority: Ovulation > Period > Boy > Girl > Fertile > Today
    switch (status) {
      case CalendarDayStatus.ovulation:
        bgColor = const Color(0xFFFF8904); // Orange
        textColor = Colors.white;
        break;
      case CalendarDayStatus.period:
        bgColor = null; // No fill
        textColor = AppColors.darkText;
        break;
      case CalendarDayStatus.boy:
        bgColor = const Color(0xFF4176EC); // Blue
        textColor = Colors.white;
        break;
      case CalendarDayStatus.girl:
        bgColor = const Color(0xFFF47CC0); // Light Pink
        textColor = Colors.white;
        break;
      case CalendarDayStatus.fertile:
        bgColor = const Color(0xFF00C950); // Green
        textColor = Colors.white;
        break;
      case CalendarDayStatus.none:
        if (isToday) {
          bgColor = const Color(0xFF334155); // Slate
          textColor = Colors.white;
        }
        break;
    }

    return GestureDetector(
      onTap: () => setState(() => _selectedCalendarDate = date),
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSameDay(date, _selectedCalendarDate)
                ? AppColors.fertilebutton
                : status == CalendarDayStatus.period
                ? const Color(0xFFE84279)
                : bgColor == null
                ? AppColors.inputSideColor.withOpacity(0.3)
                : Colors.transparent,
            width: isSameDay(date, _selectedCalendarDate) ? 2 : 1,
          ),
        ),
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              fontSize: 14.sp,
              color: textColor,
              fontWeight: isToday || status != CalendarDayStatus.none
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          _buildLegendItem(
            'Period',
            'assets/images/period.png',
            const Color(0xFFE84279),
          ),
          SizedBox(width: 12.w),
          _buildLegendItem(
            'Fertile',
            'assets/images/hert.png',
            const Color(0xFF00C950),
          ),
          SizedBox(width: 12.w),
          _buildLegendItem(
            'Ovulation',
            'assets/images/egg.png',
            const Color(0xFFFF8904),
          ),
          SizedBox(width: 12.w),
          _buildLegendItem(
            'Girl',
            'assets/images/girl.png',
            const Color(0xFFF47CC0),
          ),
          SizedBox(width: 12.w),
          _buildLegendItem(
            'Boy',
            'assets/images/boy.png',
            const Color(0xFF4176EC),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, String imagePath, Color color) {
    return Row(
      children: [
        Container(
          width: 8.w,
          height: 8.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: AppColors.mutedText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
