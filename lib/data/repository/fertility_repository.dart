import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fertility_tracker/service/model/cycle_model.dart';
import 'package:fertility_tracker/service/model/period_log.dart';
import 'package:fertility_tracker/service/model/mood_log.dart';
import 'package:fertility_tracker/service/model/symptom_log.dart';
import 'package:fertility_tracker/service/model/voice_log.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FertilityRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  // Cycle Details
  Future<void> saveCycleDetails(CycleDetails details) async {
    await _firestore.collection('users').doc(_uid).set({
      'cycle_details': details.toJson(),
    }, SetOptions(merge: true));
  }

  Future<CycleDetails?> getCycleDetails() async {
    final doc = await _firestore.collection('users').doc(_uid).get();
    if (doc.exists && doc.data()?['cycle_details'] != null) {
      return CycleDetails.fromJson(doc.data()?['cycle_details']);
    }
    return null;
  }

  // Period Logs
  Future<void> addPeriodLog(PeriodLog log) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('period_logs')
        .add(log.toJson());
  }

  Stream<List<PeriodLog>> getPeriodLogs() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('period_logs')
        .orderBy('startDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PeriodLog.fromJson(doc.data(), id: doc.id))
              .toList(),
        );
  }

  Future<void> deletePeriodLog(String id) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('period_logs')
        .doc(id)
        .delete();
  }

  Future<void> clearPeriodLogs() async {
    final snapshots = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('period_logs')
        .get();

    for (var doc in snapshots.docs) {
      await doc.reference.delete();
    }
  }

  // Mood Logs
  Future<void> addMoodLog(MoodLog log) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('mood_logs')
        .add(log.toJson());
  }

  Stream<List<MoodLog>> getMoodLogs() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('mood_logs')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MoodLog.fromJson(doc.data(), id: doc.id))
              .toList(),
        );
  }

  // Symptom Logs
  Future<void> addSymptomLog(SymptomLog log) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('symptom_logs')
        .add(log.toJson());
  }

  Stream<List<SymptomLog>> getSymptomLogs() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('symptom_logs')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SymptomLog.fromJson(doc.data(), id: doc.id))
              .toList(),
        );
  }

  Future<void> deleteSymptomLog(String id) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('symptom_logs')
        .doc(id)
        .delete();
  }

  Future<void> deleteMoodLog(String id) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('mood_logs')
        .doc(id)
        .delete();
  }

  // Voice Logs
  Future<void> addVoiceLog(VoiceLog log) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('voice_logs')
        .add(log.toJson());
  }

  Stream<List<VoiceLog>> getVoiceLogs() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('voice_logs')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VoiceLog.fromJson(doc.data(), id: doc.id))
              .toList(),
        );
  }

  Future<void> deleteVoiceLog(String id) async {
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('voice_logs')
        .doc(id)
        .delete();
  }
}
