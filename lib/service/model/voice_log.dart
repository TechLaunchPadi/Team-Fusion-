class VoiceLog {
  final String? id;
  final DateTime date;
  final String transcription;
  final String? audioPath;
  final DateTime createdAt;

  VoiceLog({
    this.id,
    required this.date,
    required this.transcription,
    this.audioPath,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'transcription': transcription,
      'audioPath': audioPath,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory VoiceLog.fromJson(Map<String, dynamic> json, {String? id}) {
    return VoiceLog(
      id: id,
      date: DateTime.parse(json['date']),
      transcription: json['transcription'],
      audioPath: json['audioPath'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
