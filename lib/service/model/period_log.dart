import 'package:cloud_firestore/cloud_firestore.dart';

enum FlowIntensity { spotting, light, medium, heavy }

class PeriodLog {
  final String? id;
  final DateTime startDate;
  final DateTime? endDate;
  final FlowIntensity intensity;
  final String? notes;
  final DateTime createdAt;

  PeriodLog({
    this.id,
    required this.startDate,
    this.endDate,
    required this.intensity,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'intensity': intensity.name,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory PeriodLog.fromJson(Map<String, dynamic> json, {String? id}) {
    return PeriodLog(
      id: id,
      startDate: (json['startDate'] as Timestamp).toDate(),
      endDate: json['endDate'] != null
          ? (json['endDate'] as Timestamp).toDate()
          : null,
      intensity: FlowIntensity.values.byName(json['intensity'] ?? 'medium'),
      notes: json['notes'],
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }
}
