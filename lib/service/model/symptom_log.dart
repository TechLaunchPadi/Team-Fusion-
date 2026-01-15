import 'package:cloud_firestore/cloud_firestore.dart';

enum SymptomType {
  acne,
  fatigue,
  backache,
  cramps,
  headache,
  bloating,
  tenderness,
  nausea,
  spotting,
  moodSwings,
}

class SymptomLog {
  final String? id;
  final DateTime date;
  final List<SymptomType> symptoms;
  final DateTime createdAt;

  SymptomLog({
    this.id,
    required this.date,
    required this.symptoms,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': Timestamp.fromDate(date),
      'symptoms': symptoms.map((s) => s.name).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory SymptomLog.fromJson(Map<String, dynamic> json, {String? id}) {
    return SymptomLog(
      id: id,
      date: (json['date'] as Timestamp).toDate(),
      symptoms: (json['symptoms'] as List<dynamic>)
          .map((s) => SymptomType.values.byName(s as String))
          .toList(),
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }
}
