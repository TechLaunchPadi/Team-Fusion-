class NotificationPreferences {
  final bool periodReminder;
  final bool fertileWindowAlerts;
  final bool ovulationDay;
  final bool logMoodSymptoms;
  final String notificationTime; // Format: "HH:mm"

  NotificationPreferences({
    this.periodReminder = false,
    this.fertileWindowAlerts = false,
    this.ovulationDay = false,
    this.logMoodSymptoms = false,
    this.notificationTime = "09:00",
  });

  Map<String, dynamic> toJson() {
    return {
      'period_reminder': periodReminder,
      'fertile_window_alerts': fertileWindowAlerts,
      'ovulation_day': ovulationDay,
      'log_mood_symptoms': logMoodSymptoms,
      'notification_time': notificationTime,
    };
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      periodReminder: json['period_reminder'] ?? false,
      fertileWindowAlerts: json['fertile_window_alerts'] ?? false,
      ovulationDay: json['ovulation_day'] ?? false,
      logMoodSymptoms: json['log_mood_symptoms'] ?? false,
      notificationTime: json['notification_time'] ?? "09:00",
    );
  }

  NotificationPreferences copyWith({
    bool? periodReminder,
    bool? fertileWindowAlerts,
    bool? ovulationDay,
    bool? logMoodSymptoms,
    String? notificationTime,
  }) {
    return NotificationPreferences(
      periodReminder: periodReminder ?? this.periodReminder,
      fertileWindowAlerts: fertileWindowAlerts ?? this.fertileWindowAlerts,
      ovulationDay: ovulationDay ?? this.ovulationDay,
      logMoodSymptoms: logMoodSymptoms ?? this.logMoodSymptoms,
      notificationTime: notificationTime ?? this.notificationTime,
    );
  }
}
