import 'package:fertility_tracker/service/model/cycle_model.dart';
import 'package:fertility_tracker/service/model/period_log.dart';

class FertilityService {
  // Cycle Calculations
  int calculateCurrentCycleDay(CycleDetails details, {List<PeriodLog>? logs}) {
    final anchorDate = _getLatestAnchorDate(details, logs);
    final diff = DateTime.now().difference(anchorDate).inDays;
    // Return actual days passed + 1. If diff is 29, it's Day 30.
    // Do not modulo here, so users can see "Day 35" if they are late.
    return diff + 1;
  }

  DateTime calculateNextPeriodDate(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final anchorDate = _getLatestAnchorDate(details, logs);
    // Next period is simply anchor + avg length.
    // We do NOT want to skip cycles. If the user is late, this date will be in the past,
    // which effectively communicates "Late by X days".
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
      ovulation.subtract(const Duration(days: 3)),
    ];
  }

  List<DateTime> calculateBoyDays(
    CycleDetails details, {
    List<PeriodLog>? logs,
  }) {
    final ovulation = calculateOvulationDate(details, logs: logs);
    return [ovulation.subtract(const Duration(days: 1)), ovulation];
  }

  DateTime _getLatestAnchorDate(CycleDetails details, List<PeriodLog>? logs) {
    if (logs == null || logs.isEmpty) return details.lmpDate;

    // Filter out future logs to prevent negative cycle days
    final now = DateTime.now();
    // Normalize now to remove time component for fair comparison (optional, but safer to just use exact)
    // Actually, simple comparison: we only want logs that have already happened or are happening today.
    final validLogs = logs
        .where((l) => l.startDate.isBefore(now.add(const Duration(days: 1))))
        .toList();

    if (validLogs.isEmpty) return details.lmpDate;

    // Sort logs by start date descending to find the most recent one
    validLogs.sort((a, b) => b.startDate.compareTo(a.startDate));

    final latestLogStart = validLogs.first.startDate;

    // If we have a log that is after or same as initial LMP, use it as the anchor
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
    // Find the latest log that happened BEFORE or ON this 'date'
    DateTime anchorDate = details.lmpDate;
    if (logs != null) {
      for (final log in logs) {
        if (log.startDate.isBefore(date) || isSameDay(log.startDate, date)) {
          if (log.startDate.isAfter(anchorDate)) {
            anchorDate = log.startDate;
          }
        }
      }
    }

    // Safety check: Ensure valid cycle length for visualization (min 21 days)
    final cycleLength = details.averageCycleLength < 21
        ? 28
        : details.averageCycleLength;
    final periodLength = details.periodLength;

    // Calculate how many cycles have passed since anchorDate
    final daysSinceAnchor = date.difference(anchorDate).inDays;

    if (daysSinceAnchor >= 0) {
      final dayInCycle = (daysSinceAnchor % cycleLength) + 1;

      // Period
      if (dayInCycle <= periodLength) {
        return CalendarDayStatus.period;
      }

      final ovulationDay = cycleLength - 14;

      // Ovulation
      if (dayInCycle == ovulationDay) {
        return CalendarDayStatus.ovulation;
      }

      // Boy Days: Ovulation Day and Day Before (Shettles Method)
      if (dayInCycle == ovulationDay || dayInCycle == (ovulationDay - 1)) {
        return CalendarDayStatus.boy;
      }

      // Girl Days: 4 to 3 days before ovulation (Matches FertilityService logic)
      if (dayInCycle >= (ovulationDay - 4) &&
          dayInCycle <= (ovulationDay - 3)) {
        return CalendarDayStatus.girl;
      }

      // Fertile Window: Ovulation - 4 to Ovulation + 1
      if (dayInCycle >= (ovulationDay - 4) &&
          dayInCycle <= (ovulationDay + 1)) {
        return CalendarDayStatus.fertile;
      }
    }

    return CalendarDayStatus.none;
  }
}

enum CalendarDayStatus { period, ovulation, fertile, girl, boy, none }
