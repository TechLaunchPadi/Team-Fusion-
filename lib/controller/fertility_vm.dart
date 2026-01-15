import 'package:fertility_tracker/controller/base.vm.dart';
import 'package:fertility_tracker/data/repository/fertility_repository.dart';
import 'package:fertility_tracker/service/fertility_service.dart';
import 'package:fertility_tracker/service/locator.dart';
import 'package:fertility_tracker/service/model/cycle_model.dart';
import 'package:fertility_tracker/service/model/mood_log.dart';
import 'package:fertility_tracker/service/model/period_log.dart';
import 'package:fertility_tracker/service/model/symptom_log.dart';
import 'package:fertility_tracker/service/model/voice_log.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FertilityViewModel extends BaseViewModel {
  final FertilityRepository _repository = getIt<FertilityRepository>();
  final FertilityService _service = getIt<FertilityService>();

  CycleDetails? cycleDetails;
  List<PeriodLog> periodLogs = [];
  List<MoodLog> moodLogs = [];
  List<SymptomLog> symptomLogs = [];
  List<VoiceLog> voiceLogs = [];
  bool isFetchingData = false;

  // Form Controllers for Mood Logging
  DateTime selectedMoodDate = DateTime.now();
  List<MoodType> selectedMoods = []; // Changed to list

  // Form Controllers for Symptom Logging
  DateTime selectedSymptomDate = DateTime.now();
  List<SymptomType> selectedSymptoms = [];

  // Form Controllers for Cycle Details (Onboarding)
  final TextEditingController lmpDateController = TextEditingController();
  final TextEditingController cycleLengthController = TextEditingController();
  final TextEditingController periodLengthController = TextEditingController();
  bool irregularCycle = false;

  // Form Controllers for Period Logging
  DateTime selectedPeriodStartDate = DateTime.now();
  DateTime? selectedPeriodEndDate;
  FlowIntensity selectedIntensity = FlowIntensity.medium;
  final TextEditingController periodNotes = TextEditingController();

  Future<void> init() async {
    isFetchingData = true;
    notifyListeners();
    cycleDetails = await _repository.getCycleDetails();
    _repository.getPeriodLogs().listen((logs) {
      periodLogs = logs;
      notifyListeners();
    });
    _repository.getMoodLogs().listen((logs) {
      moodLogs = logs;
      notifyListeners();
    });
    _repository.getSymptomLogs().listen((logs) {
      symptomLogs = logs;
      notifyListeners();
    });
    isFetchingData = false;
    notifyListeners();
  }

  // Cycle Details Operations (Onboarding)
  Future<void> saveCycleDetails() async {
    startLoader();
    try {
      final lmp = DateFormat('MM/dd/yyyy').parse(lmpDateController.text);
      final cycleLen = int.parse(cycleLengthController.text);
      final periodLen = int.parse(periodLengthController.text);

      final details = CycleDetails(
        lmpDate: lmp,
        averageCycleLength: cycleLen,
        periodLength: periodLen,
        isIrregular: irregularCycle,
        updatedAt: DateTime.now(),
      );

      // Clear existing logs to prevent conflicts with new setup
      // This solves the issue where users accidentally create logs inconsistent with new LMP
      await _repository.clearPeriodLogs();
      periodLogs = []; // Clear local state

      await _repository.saveCycleDetails(details);
      cycleDetails = details;

      // Save local flag for navigation
      await cache.setBoolPreference('cycle_setup_completed', true);

      stopLoader();
      notifyListeners();
    } catch (e) {
      stopLoader();
      print("Error saving cycle details: $e");
      rethrow;
    }
  }

  // Period Log Operations
  Future<void> addPeriodLog() async {
    startLoader();
    try {
      final log = PeriodLog(
        startDate: selectedPeriodStartDate,
        endDate: selectedPeriodEndDate,
        intensity: selectedIntensity,
        notes: periodNotes.text,
        createdAt: DateTime.now(),
      );
      await _repository.addPeriodLog(log);

      // Update local state immediately for UI responsiveness
      periodLogs = List<PeriodLog>.from(periodLogs)..add(log);
      await _syncCycleDetailsWithLogs(periodLogs);

      periodNotes.clear();
      selectedPeriodStartDate = DateTime.now();
      selectedPeriodEndDate = null;
      selectedIntensity = FlowIntensity.medium;
      notifyListeners();
    } catch (e) {
      print("Error adding period log: $e");
    }
    stopLoader();
  }

  Future<void> deletePeriodLog(String id) async {
    startLoader();
    try {
      await _repository.deletePeriodLog(id);
      // Update local state immediately
      periodLogs = periodLogs.where((l) => l.id != id).toList();
      await _syncCycleDetailsWithLogs(periodLogs);
      notifyListeners();
    } catch (e) {
      print("Error deleting period log: $e");
    }
    stopLoader();
  }

  Future<void> _syncCycleDetailsWithLogs(List<PeriodLog> allLogs) async {
    final currentDetails = cycleDetails;
    if (currentDetails == null) return;

    allLogs.sort((a, b) => b.startDate.compareTo(a.startDate));

    DateTime newLmp = currentDetails.lmpDate;
    int newPeriodLength = currentDetails.periodLength;
    int newCycleLength = currentDetails.averageCycleLength;
    bool changed = false;

    if (allLogs.isNotEmpty) {
      final latest = allLogs.first;

      // 1. Update LMP to the latest log's start date
      if (latest.startDate != currentDetails.lmpDate) {
        newLmp = latest.startDate;
        changed = true;
      }

      // 2. Update Period Length if latest log has an end date
      if (latest.endDate != null) {
        final duration =
            latest.endDate!.difference(latest.startDate).inDays + 1;
        if (duration > 0 && duration != currentDetails.periodLength) {
          newPeriodLength = duration;
          changed = true;
        }
      }

      // 3. Dynamic Cycle Length Calculation
      if (allLogs.length >= 2) {
        int totalDays = 0;
        int count = 0;
        for (int i = 0; i < allLogs.length - 1; i++) {
          final gap = allLogs[i].startDate
              .difference(allLogs[i + 1].startDate)
              .inDays;
          if (gap >= 20 && gap <= 45) {
            totalDays += gap;
            count++;
          }
        }
        if (count > 0) {
          final avg = (totalDays / count).round();
          if (avg != currentDetails.averageCycleLength) {
            newCycleLength = avg;
            changed = true;
          }
        }
      }
    }

    if (changed) {
      final updatedDetails = CycleDetails(
        lmpDate: newLmp,
        averageCycleLength: newCycleLength,
        periodLength: newPeriodLength,
        isIrregular: currentDetails.isIrregular,
        updatedAt: DateTime.now(),
      );
      await _repository.saveCycleDetails(updatedDetails);
      cycleDetails = updatedDetails;
    }
  }

  // Mood Log Operations
  Future<void> addMoodLog() async {
    if (selectedMoods.isEmpty) return;
    startLoader();
    final log = MoodLog(
      date: selectedMoodDate,
      moods: selectedMoods,
      createdAt: DateTime.now(),
    );
    await _repository.addMoodLog(log);
    selectedMoodDate = DateTime.now();
    selectedMoods = [];
    notifyListeners();
    stopLoader();
  }

  void toggleMood(MoodType mood) {
    if (selectedMoods.contains(mood)) {
      selectedMoods.remove(mood);
    } else {
      selectedMoods.add(mood);
    }
    notifyListeners();
  }

  Future<void> deleteMoodLog(String id) async {
    await _repository.deleteMoodLog(id);
  }

  // Symptom Log Operations
  Future<void> addSymptomLog() async {
    if (selectedSymptoms.isEmpty) return;
    startLoader();
    final log = SymptomLog(
      date: selectedSymptomDate,
      symptoms: selectedSymptoms,
      createdAt: DateTime.now(),
    );
    await _repository.addSymptomLog(log);
    selectedSymptomDate = DateTime.now();
    selectedSymptoms = [];
    notifyListeners();
    stopLoader();
  }

  void toggleSymptom(SymptomType symptom) {
    if (selectedSymptoms.contains(symptom)) {
      selectedSymptoms.remove(symptom);
    } else {
      selectedSymptoms.add(symptom);
    }
    notifyListeners();
  }

  Future<void> deleteSymptomLog(String id) async {
    await _repository.deleteSymptomLog(id);
  }

  // Dashboard Predictions Getters
  // Voice Log Operations (In-Memory for now as Repo doesn't support it yet)
  Future<void> addVoiceLog(VoiceLog log) async {
    startLoader();
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));
    voiceLogs.insert(0, log);
    notifyListeners();
    stopLoader();
  }

  Future<void> deleteVoiceLog(DateTime date) async {
    // Basic deletion by date for now since we don't have IDs
    voiceLogs.removeWhere((log) => log.date == date);
    notifyListeners();
  }

  int get currentDay => cycleDetails != null
      ? _service.calculateCurrentCycleDay(cycleDetails!, logs: periodLogs)
      : 1;
  DateTime? get nextPeriod => cycleDetails != null
      ? _service.calculateNextPeriodDate(cycleDetails!, logs: periodLogs)
      : null;
  DateTime? get ovulationDate => cycleDetails != null
      ? _service.calculateOvulationDate(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get fertileWindow => cycleDetails != null
      ? _service.calculateFertileWindow(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get girlDays => cycleDetails != null
      ? _service.calculateGirlDays(cycleDetails!, logs: periodLogs)
      : null;
  List<DateTime>? get boyDays => cycleDetails != null
      ? _service.calculateBoyDays(cycleDetails!, logs: periodLogs)
      : null;

  @override
  // ignore: must_call_super
  void dispose() {
    // This ViewModel is a Singleton/LazySingleton.
    // We override dispose to prevent BaseView from disposing it when a view pops.
    // It should live for the entire app lifecycle.
  }
}
