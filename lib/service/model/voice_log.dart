class VoiceLog {
  final DateTime date;
  final String transcription;
  final String audioPath;
  final DateTime createdAt;

  VoiceLog({
    required this.date,
    required this.transcription,
    required this.audioPath,
    required this.createdAt,
  });

  // Add factory for JSON serialization if needed later
}
