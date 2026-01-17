import 'package:fertility_tracker/service/model/cycle_model.dart';
import 'package:fertility_tracker/service/model/period_log.dart';

class FertilityService {
  // Cycle Calculations
  int calculateCurrentCycleDay(CycleDetails details, {List<PeriodLog>? logs}) {
    final anchorDate = _getLatestAnchorDate(details, logs);
    final now = DateTime.now();
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final normalizedAnchor = DateTime(
      anchorDate.year,
      anchorDate.month,
      anchorDate.day,
    );

    final diff = normalizedNow.difference(normalizedAnchor).inDays;
    return diff + 1;
  }

  DateTime calculateNextPeriodDate(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final anchorDate = _getLatestAnchorDate(details, logs);
    return anchorDate.add(Duration(days: details.averageCycleLength));
  }

  DateTime calculateOvulationDate(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final nextPeriod = calculateNextPeriodDate(details, logs: logs);
    return nextPeriod.subtract(const Duration(days: 14));
  }

  List<DateTime> calculateFertileWindow(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final ovulation = calculateOvulationDate(details, logs: logs);
    return [
      ovulation.subtract(const Duration(days: 4)),
      ovulation.add(const Duration(days: 1)),
    ];
  }

  // Shettles Method Predictions
  List<DateTime> calculateGirlDays(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final ovulation = calculateOvulationDate(details, logs: logs);
    return [
      ovulation.subtract(const Duration(days: 4)),
      ovulation.subtract(const Duration(days: 2)),
    ];
  }

  List<DateTime> calculateBoyDays(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final ovulation = calculateOvulationDate(details, logs: logs);
    return [ovulation, ovulation.add(const Duration(days: 1))];
  }

  DateTime _getLatestAnchorDate(CycleDetails details, List<PeriodLog>? logs) {
    if (logs == null || logs.isEmpty) return details.lmpDate;

    final now = DateTime.now();
    final validLogs = logs
        .where((l) => l.startDate.isBefore(now.add(const Duration(days: 1))))
        .toList();

    if (validLogs.isEmpty) return details.lmpDate;

    validLogs.sort((a, b) => b.startDate.compareTo(a.startDate));

    final latestLogStart = validLogs.first.startDate;

    return latestLogStart.isAfter(details.lmpDate) ||
            isSameDay(latestLogStart, details.lmpDate)
        ? latestLogStart
        : details.lmpDate;
  }

  bool isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  CalendarDayStatus getDayStatus(
    DateTime date,
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    // Normalize all dates to midnight for consistent comparisons
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedLmp = DateTime(
      details.lmpDate.year,
      details.lmpDate.month,
      details.lmpDate.day,
    );

    DateTime anchorDate = normalizedLmp;
    if (logs != null) {
      for (final log in logs) {
        final logStart = DateTime(
          log.startDate.year,
          log.startDate.month,
          log.startDate.day,
        );
        if (logStart.isBefore(normalizedDate) ||
            logStart.isAtSameMomentAs(normalizedDate)) {
          if (logStart.isAfter(anchorDate)) {
            anchorDate = logStart;
          }
        }
      }
    }

    final cycleLength = details.averageCycleLength < 21
        ? 28
        : details.averageCycleLength;
    final periodLength = details.periodLength;

    final daysSinceAnchor = normalizedDate.difference(anchorDate).inDays;

    if (daysSinceAnchor >= 0) {
      final dayInCycle = (daysSinceAnchor % cycleLength) + 1;

      if (dayInCycle <= periodLength) {
        return CalendarDayStatus.period;
      }

      final ovulationDay = cycleLength - 14;

      if (dayInCycle == ovulationDay) {
        return CalendarDayStatus.ovulation;
      }

      // Boy Days: Day 0, +1 relative to ovulation
      if (dayInCycle >= ovulationDay && dayInCycle <= (ovulationDay + 1)) {
        return CalendarDayStatus.boy;
      }

      // Girl Days: Day -4 to -2 relative to ovulation
      if (dayInCycle >= (ovulationDay - 4) &&
          dayInCycle <= (ovulationDay - 2)) {
        return CalendarDayStatus.girl;
      }

      // Fertile Window: Ovulation - 5 to Ovulation + 1
      if (dayInCycle >= (ovulationDay - 5) &&
          dayInCycle <= (ovulationDay + 1)) {
        return CalendarDayStatus.fertile;
      }
    }

    return CalendarDayStatus.none;
  }
}

enum CalendarDayStatus { period, ovulation, fertile, girl, boy, none }
