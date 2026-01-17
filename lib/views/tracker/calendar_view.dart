import 'package:dotted_border/dotted_border.dart';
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
import 'package:provider/provider.dart';
import 'package:fertility_tracker/provider/app_localization.dart';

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
      autoDispose: false,
      onModelReady: (model) {},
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
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 8.w),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: Colors.black,
                        size: 20,
                      ),
                      onPressed: () => model.setTabIndex(0),
                    ),
                  ),
                  Text(
                    context.watch<AppLocalizations>().translate(
                      'calendar_title',
                    ),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkText,
                    ),
                  ),
                ],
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
            // _buildLegend(model),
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
    final localizations = context.watch<AppLocalizations>();
    String eventName = localizations.translate("normal_day");
    String description = localizations.translate("normal_day_desc");
    Color themeColor = AppColors.mutedText;

    if (model.cycleDetails != null) {
      final status = _service.getDayStatus(
        date,
        model.cycleDetails!,
        logs: model.periodLogs,
      );

      switch (status) {
        case CalendarDayStatus.ovulation:
          eventName = localizations.translate("ovulation");
          description = localizations.translate("ovulation_day_desc");
          themeColor = const Color(0xFFFF8904);
          break;
        case CalendarDayStatus.girl:
          eventName = localizations.translate("girl_window");
          description = localizations.translate("girl_window_desc");
          themeColor = const Color(0xFFF47CC0);
          break;
        case CalendarDayStatus.boy:
          eventName = localizations.translate("boy_window");
          description = localizations.translate("boy_window_desc");
          themeColor = const Color(0xFF4176EC);
          break;
        case CalendarDayStatus.period:
          if (model.calendarViewMode == 0) {
            eventName = localizations.translate("period_day");
            description = localizations.translate("period_day_desc");
            themeColor = const Color(0xFFE84279);
          }
          break;
        case CalendarDayStatus.fertile:
          if (model.calendarViewMode == 0) {
            eventName = localizations.translate("fertile_window");
            description = localizations.translate("fertile_window_desc");
            themeColor = const Color(0xFF00C950);
          }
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
          _buildDetailActionRow(
            localizations.translate("symptoms"),
            model.selectedSymptoms.isEmpty
                ? localizations.translate("add_symptoms")
                : model.selectedSymptoms
                      .map((s) => localizations.translate(s.name))
                      .join(", "),
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const LogSymptomView(isSelectionOnly: true),
              ),
            ),
          ),
          SizedBox(height: 16.h),
          _buildDetailActionRow(
            localizations.translate("mood"),
            model.selectedMoods.isEmpty
                ? localizations.translate("add_mood")
                : model.selectedMoods
                      .map((m) => localizations.translate(m.name))
                      .join(", "),
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LogMoodView(isSelectionOnly: true),
              ),
            ),
          ),
          if (model.selectedMoods.isNotEmpty ||
              model.selectedSymptoms.isNotEmpty) ...[
            SizedBox(height: 24.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await model.saveCalendarLogs();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(localizations.translate("logs_saved")),
                      ),
                    );
                    setState(() => _selectedCalendarDate = null);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.fertilebutton,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  localizations.translate("save"),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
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

    final bool isPeriod = status == CalendarDayStatus.period;
    final bool isOvulation = status == CalendarDayStatus.ovulation;
    final bool isBoy = status == CalendarDayStatus.boy;
    final bool isGirl = status == CalendarDayStatus.girl;
    final bool isFertile =
        status == CalendarDayStatus.fertile || isBoy || isGirl;

    Color? textColor = AppColors.darkText;
    FontWeight fontWeight = FontWeight.normal;
    BoxDecoration? decoration;
    Widget? dayWidget;

    // Today indicator (Dark Bg, White Text) - High Priority
    if (isToday) {
      decoration = BoxDecoration(
        color: const Color(0xFF101828),
        borderRadius: BorderRadius.circular(4.r),
      );
      textColor = Colors.white;
      fontWeight = FontWeight.bold;
    }

    if (model.calendarViewMode == 0) {
      // Mode 0: Cycle Predictions (Show everything like the UI image)
      if (!isToday) {
        if (isPeriod) {
          dayWidget = DottedBorder(
            color: const Color(0xFFE84279),
            strokeWidth: 1.5,
            dashPattern: const [4, 4],
            borderType: BorderType.RRect,
            radius: Radius.circular(8.r),
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(fontSize: 14.sp, color: AppColors.darkText),
              ),
            ),
          );
        } else if (isOvulation) {
          textColor = const Color(0xFF00C950);
          fontWeight = FontWeight.bold;
          dayWidget = DottedBorder(
            color: const Color(0xFF00C950),
            strokeWidth: 1.5,
            dashPattern: const [4, 4],
            borderType: BorderType.RRect,
            radius: Radius.circular(8.r),
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: textColor,
                  fontWeight: fontWeight,
                ),
              ),
            ),
          );
        } else if (isFertile) {
          textColor = const Color(0xFF00C950);
          fontWeight = FontWeight.bold;
        }
      }
    } else {
      // Mode 1: Gender Timing (Show only Today, Girl, Boy, Ovulation)
      if (!isToday) {
        if (isGirl) {
          decoration = BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFF47CC0), width: 1),
          );
          textColor = const Color(0xFF00C950); // Match image green text
          fontWeight = FontWeight.bold;
        } else if (isBoy) {
          decoration = BoxDecoration(
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFF4176EC), width: 1),
          );
          textColor = const Color(0xFF00C950); // Match image green text
          fontWeight = FontWeight.bold;
        } else if (isOvulation) {
          // Ovulation gets Blue text in dotted green border (matching image analysis)
          textColor = const Color(0xFF4176EC);
          fontWeight = FontWeight.bold;
          dayWidget = DottedBorder(
            color: const Color(0xFF00C950),
            strokeWidth: 1.5,
            dashPattern: const [4, 4],
            borderType: BorderType.RRect,
            radius: Radius.circular(4.r),
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: textColor,
                  fontWeight: fontWeight,
                ),
              ),
            ),
          );
        }
      }
    }

    return GestureDetector(
      onTap: () {
        setState(() => _selectedCalendarDate = date);
        model.resetMoodSelection(date);
        model.resetSymptomSelection(date);
      },
      child: Container(
        decoration: isSameDay(date, _selectedCalendarDate)
            ? BoxDecoration(
                border: Border.all(color: AppColors.fertilebutton, width: 2),
                borderRadius: BorderRadius.circular(12.r),
              )
            : decoration,
        child:
            dayWidget ??
            Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: textColor,
                  fontWeight: fontWeight,
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildLegend(FertilityViewModel model) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          if (model.calendarViewMode == 0) ...[
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('period'),
              const Color(0xFFE84279),
              isDashed: true,
            ),
            SizedBox(width: 12.w),
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('fertile'),
              const Color(0xFF00C950),
            ),
            SizedBox(width: 12.w),
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('ovulation'),
              const Color(0xFF00C950),
              isDashed: true,
            ),
          ] else ...[
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('girl'),
              const Color(0xFFF47CC0),
            ),
            SizedBox(width: 12.w),
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('boy'),
              const Color(0xFF4176EC),
            ),
            SizedBox(width: 12.w),
            _buildLegendItem(
              context.watch<AppLocalizations>().translate('ovulation'),
              const Color(0xFF00C950),
              isDashed: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, {bool isDashed = false}) {
    return Row(
      children: [
        if (isDashed)
          DottedBorder(
            color: color,
            strokeWidth: 1.5,
            dashPattern: const [2, 2],
            borderType: BorderType.Circle,
            child: Container(
              width: 8.w,
              height: 8.w,
              decoration: const BoxDecoration(shape: BoxShape.circle),
            ),
          )
        else
          Container(
            width: 10.w,
            height: 10.w,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.mutedText,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
