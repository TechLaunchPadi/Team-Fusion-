import 'package:fertility_tracker/controller/fertility_vm.dart';
import 'package:fertility_tracker/resources/colors.dart';
import 'package:fertility_tracker/views/base.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:fertility_tracker/service/model/voice_log.dart';
import 'package:record/record.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

enum RecordingState { idle, recording, processing, transcribing, complete }

class VoiceLogView extends StatefulWidget {
  const VoiceLogView({super.key});

  @override
  State<VoiceLogView> createState() => _VoiceLogViewState();
}

class _VoiceLogViewState extends State<VoiceLogView>
    with SingleTickerProviderStateMixin {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _transcriptionController =
      TextEditingController();
  RecordingState _state = RecordingState.idle;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Audio recording
  final AudioRecorder _audioRecorder = AudioRecorder();
  final SpeechToText _speechToText = SpeechToText();
  String? _audioPath;
  bool _speechAvailable = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speechToText.initialize(
      onError: (error) => print('Speech error: $error'),
      onStatus: (status) => print('Speech status: $status'),
    );
    setState(() {});
  }

  @override
  void dispose() {
    _audioRecorder.dispose();
    _speechToText.cancel();
    _animationController.dispose();
    _transcriptionController.dispose();
    super.dispose();
  }

  void _toggleRecording() async {
    if (_state == RecordingState.idle) {
      // Request microphone permission
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission denied')),
        );
        return;
      }

      // Start recording
      try {
        final dir = await getApplicationDocumentsDirectory();
        _audioPath =
            '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

        await _audioRecorder.start(RecordConfig(), path: _audioPath!);

        setState(() => _state = RecordingState.recording);
        _animationController.repeat(reverse: true);

        // Start live speech recognition
        if (_speechAvailable) {
          _speechToText.listen(
            onResult: (result) {
              // Live transcription updates (optional visual feedback)
            },
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Recording error: $e')));
      }
    } else if (_state == RecordingState.recording) {
      // Stop recording and transcribe
      try {
        await _audioRecorder.stop();
        await _speechToText.stop();

        _animationController.stop();
        _animationController.reset();
        setState(() => _state = RecordingState.processing);

        await Future.delayed(const Duration(milliseconds: 500));

        // Move to transcribing
        setState(() {
          _state = RecordingState.transcribing;
          _transcriptionController.text = "Transcribing your note...";
        });

        await Future.delayed(const Duration(milliseconds: 500));

        // Get final transcription
        final transcription = _speechToText.lastRecognizedWords.isNotEmpty
            ? _speechToText.lastRecognizedWords
            : "Could not transcribe audio. Please try again.";

        setState(() {
          _state = RecordingState.complete;
          _transcriptionController.text = transcription;
        });
      } catch (e) {
        setState(() {
          _state = RecordingState.idle;
          _transcriptionController.clear();
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error stopping recording: $e')));
      }
    }
  }

  void _saveLog(FertilityViewModel model) async {
    if (_state != RecordingState.complete ||
        _transcriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please record a note first')),
      );
      return;
    }

    final log = VoiceLog(
      date: _selectedDate,
      transcription: _transcriptionController.text,
      audioPath: _audioPath ?? 'no_audio_path',
      createdAt: DateTime.now(),
    );

    await model.addVoiceLog(log);
    if (mounted) {
      _transcriptionController.clear();
      _audioPath = null;
      setState(() => _state = RecordingState.idle);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Voice note saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseView<FertilityViewModel>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: AppColors.backgroundColor,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: AppColors.darkText),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Log Symptoms', // Matches design text
              style: TextStyle(
                color: AppColors.darkText,
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Divider(
                height: 1,
                color: AppColors.inputSideColor.withOpacity(0.5),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('Start Date'),
                SizedBox(height: 8.h),
                _buildDatePicker(context),
                SizedBox(height: 40.h),

                // Microphone Button
                Center(
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: _toggleRecording,
                        child: AnimatedBuilder(
                          animation: _scaleAnimation,
                          builder: (context, child) {
                            final double outerSize =
                                _state == RecordingState.recording
                                ? 120.w * _scaleAnimation.value
                                : 120.w;
                            return Container(
                              width: outerSize,
                              height: outerSize,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _state == RecordingState.recording
                                    ? const Color(0xFFF2723B).withOpacity(0.3)
                                    : Colors.transparent,
                              ),
                              child: Center(
                                child: Container(
                                  width: 80.w,
                                  height: 80.w,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFF2723B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.mic_none_outlined,
                                    color: Colors.white,
                                    size: 40.sp,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        _state == RecordingState.idle
                            ? 'Tap to start recording'
                            : _state == RecordingState.recording
                            ? 'Recording... Tap to stop'
                            : _state == RecordingState.processing
                            ? 'Processing...'
                            : '',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40.h),

                // Transcription Box - Only show when transcribing or complete
                if (_state == RecordingState.transcribing ||
                    _state == RecordingState.complete) ...[
                  _buildLabel('Transcription'),
                  SizedBox(height: 8.h),
                  Container(
                    height: 120.h,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.logoOrange),
                    ),
                    child: TextField(
                      controller: _transcriptionController,
                      maxLines: null,
                      decoration: const InputDecoration(
                        hintText: 'Your transcribed note will appear here...',
                        border: InputBorder.none,
                      ),
                      style: TextStyle(
                        color: AppColors.darkText,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 32.h),
                ],

                // Previous Notes
                Row(
                  children: [
                    Icon(
                      Icons.volume_up_outlined,
                      size: 18.sp,
                      color: AppColors.darkText,
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      'Previous Voice Notes',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkText,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),
                if (model.voiceLogs.isEmpty)
                  Text(
                    'No voice notes yet',
                    style: TextStyle(color: AppColors.mutedText),
                  )
                else
                  ...model.voiceLogs.map((log) => _buildVoiceNoteCard(log)),

                SizedBox(height: 32.h),
                ElevatedButton(
                  onPressed: () => _saveLog(model),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CB088),
                    minimumSize: Size(double.infinity, 50.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  child: Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(color: AppColors.darkText, fontSize: 14.sp),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: _selectedDate,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppColors.logoOrange,
                  onPrimary: Colors.white,
                  onSurface: AppColors.darkText,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null && picked != _selectedDate) {
          setState(() => _selectedDate = picked);
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.logoOrange),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMM d, yyyy').format(_selectedDate),
              style: TextStyle(color: AppColors.mutedText, fontSize: 16.sp),
            ),
            Icon(
              Icons.calendar_today_outlined,
              color: AppColors.mutedText,
              size: 20.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceNoteCard(VoiceLog log) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.inputSideColor.withOpacity(0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF2723B), // Orange
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(Icons.mic, color: Colors.white, size: 20.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMM d, yyyy').format(log.date),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.mutedText,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: const BoxDecoration(
                        color: Color(0xFF4CB088),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        size: 12.sp,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  log.transcription,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.darkText,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
