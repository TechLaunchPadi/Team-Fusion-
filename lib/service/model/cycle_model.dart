import 'package:cloud_firestore/cloud_firestore.dart';

class CycleDetails {
  final DateTime lmpDate;
  final int averageCycleLength;
  final int periodLength;
  final bool isIrregular;
  final DateTime updatedAt;

  CycleDetails({
    required this.lmpDate,
    required this.averageCycleLength,
    required this.periodLength,
    required this.isIrregular,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'lmpDate': Timestamp.fromDate(lmpDate),
      'averageCycleLength': averageCycleLength,
      'periodLength': periodLength,
      'isIrregular': isIrregular,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  factory CycleDetails.fromJson(Map<String, dynamic> json) {
    return CycleDetails(
      lmpDate: (json['lmpDate'] as Timestamp).toDate(),
      averageCycleLength: json['averageCycleLength'] ?? 28,
      periodLength: json['periodLength'] ?? 5,
      isIrregular: json['isIrregular'] ?? false,
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
    );
  }
}
