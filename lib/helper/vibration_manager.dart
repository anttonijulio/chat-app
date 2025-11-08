import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

import 'logger.dart';

class VibrationManager {
  VibrationManager._internal();

  static final VibrationManager _instance = VibrationManager._internal();

  static VibrationManager get instance => _instance;

  bool supportVibration = false;

  Future<void> init() async {
    supportVibration = await Vibration.hasVibrator();
    if (kDebugMode) log("supportVibration? $supportVibration");
  }

  Future<void> vibrate({int durationInMs = 100}) async {
    if (!supportVibration) return;
    return Vibration.vibrate(duration: durationInMs);
  }

  Future<void> cancel() {
    return Vibration.cancel();
  }
}
