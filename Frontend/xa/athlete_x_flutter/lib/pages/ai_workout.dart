import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../main.dart';
import '../widgets/ax_scaffold.dart';
import '../services/api.dart';

class AIWorkoutPage extends StatefulWidget {
  final String workoutId;
  final String exercise;

  const AIWorkoutPage({
    super.key,
    required this.workoutId,
    required this.exercise,
  });

  @override
  State<AIWorkoutPage> createState() => _AIWorkoutPageState();
}

class _AIWorkoutPageState extends State<AIWorkoutPage> {
  CameraController? _cameraController;
  Future<void>? _initializeControllerFuture;

  int reps = 0;
  String feedback = "Waiting...";
  bool running = false;
  Timer? _timer;

  late String currentExercise;

  static const accent = Color(0xFF00B3FF);

  @override
  void initState() {
    super.initState();
    currentExercise = widget.exercise;
    _setupCamera();
  }

  Future<void> _setupCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      _initializeControllerFuture = _cameraController!.initialize();
      await _initializeControllerFuture;

      if (!mounted) return;
      setState(() {});
    } catch (e) {
      debugPrint("Camera init failed: $e");
      if (!mounted) return;
      setState(() => feedback = "Camera initialization failed");
    }
  }

  Future<void> _sendFrame() async {
    if (!running || !(_cameraController?.value.isInitialized ?? false)) return;
    if (_cameraController!.value.isTakingPicture) return;

    try {
      final XFile file = await _cameraController!.takePicture();
      final bytes = await File(file.path).readAsBytes();
      final base64Image = base64Encode(bytes);

      final result = await ApiService.analyzePosture(base64Image);

      if (!mounted) return;

      final repValid = result['repValid'] == true;
      final corrections = result['corrections']?.toString() ?? "Good form!";
      final confidence = (result['confidence'] ?? 0.0).toDouble();

      setState(() {
        if (repValid) reps += 1;
        feedback =
            "$corrections (Confidence: ${(confidence * 100).toStringAsFixed(1)}%)";
      });
    } catch (e, st) {
      debugPrint("Frame capture error: $e\n$st");
      if (!mounted) return;
      setState(() {
        feedback = "Error analyzing frame. Retrying...";
      });
    }
  }

  void _startWorkout() {
    if (!mounted) return;
    setState(() {
      running = true;
      reps = 0;
      feedback = "Analyzing...";
    });

    _timer = Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted && running) {
        _sendFrame();
      }
    });
  }

  void _stopWorkout() {
    _timer?.cancel();
    if (!mounted) return;
    setState(() => running = false);
  }

  void _switchExercise() {
    if (!mounted) return;
    setState(() {
      currentExercise = currentExercise == 'Squats' ? 'Push-ups' : 'Squats';
      reps = 0;
      feedback = "Waiting...";
    });
  }

  @override
  void dispose() {
    _stopWorkout();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();

    return AXScaffold(
      title:
          '${tr("ai_workout.title")} • ${tr("ai_workout.exercises.$currentExercise")}',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: Center(
            child: Text(
              '${tr("ai_workout.focus_mode")}: ${app.focusMode}',
              style:
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 220,
              width: double.infinity,
              child: _initializeControllerFuture == null
                  ? const Center(child: CircularProgressIndicator())
                  : FutureBuilder(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done &&
                            _cameraController != null &&
                            _cameraController!.value.isInitialized) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: CameraPreview(_cameraController!),
                          );
                        } else {
                          return const Center(child: CircularProgressIndicator());
                        }
                      },
                    ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: _kpi(tr('ai_workout.reps'), reps.toString())),
                const SizedBox(width: 14),
                Expanded(child: _kpi(tr('ai_workout.feedback'), feedback)),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              children: [
                if (!running)
                  FilledButton(
                    onPressed: _startWorkout,
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 17),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    child: Text(tr('ai_workout.start')),
                  ),
                if (running)
                  FilledButton(
                    onPressed: _stopWorkout,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28, vertical: 14),
                      textStyle: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 17),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13)),
                    ),
                    child: Text(tr('ai_workout.end_save')),
                  ),
                OutlinedButton(
                  onPressed: _switchExercise,
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: accent, width: 2),
                    foregroundColor: accent,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    textStyle:
                        const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13)),
                  ),
                  child: Text(tr('ai_workout.switch_exercise')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpi(String title, String val) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.025),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.19), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Text(
            val,
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

