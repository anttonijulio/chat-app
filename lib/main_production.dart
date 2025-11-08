import 'package:chat_app/build_config.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'helper/vibration_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  BuildConfig.init(flavor: Flavor.prod);
  await VibrationManager.instance.init();
  runApp(const App());
}
