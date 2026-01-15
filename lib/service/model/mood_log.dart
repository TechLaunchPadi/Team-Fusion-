import 'package:cloud_firestore/cloud_firestore.dart';

enum MoodType { happy, sad, anxious, energetic, calm, irritable, neutral }

class MoodLog {
  final String? id;
  final DateTime date;
  final List<MoodType> moods; // Changed from single mood to list
  final DateTime createdAt;

  MoodLog({
    this.id,
    required this.date,
    required this.moods, // Changed parameter name
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': Timestamp.fromDate(date),
      'moods': moods.map((m) => m.name).toList(), // Changed to list
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory MoodLog.fromJson(Map<String, dynamic> json, {String? id}) {
    // Handle both old single mood and new multiple moods format
    List<MoodType> moodList;
    if (json['moods'] != null) {
      moodList = (json['moods'] as List<dynamic>)
          .map((m) => MoodType.values.byName(m as String))
          .toList();
    } else if (json['mood'] != null) {
      // Backward compatibility with old single mood format
      moodList = [MoodType.values.byName(json['mood'] ?? 'neutral')];
    } else {
      moodList = [MoodType.neutral];
    }

    return MoodLog(
      id: id,
      date: (json['date'] as Timestamp).toDate(),
      moods: moodList,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }
}
