import 'dart:async';
import 'dart:developer' as d;

import 'package:flutter/foundation.dart';

void log(
  String message, {
  bool enableInRelease = false,
  DateTime? time,
  int? sequenceNumber,
  int level = 0,
  String name = '',
  Zone? zone,
  Object? error,
  StackTrace? stackTrace,
}) {
  if (enableInRelease) {
    debugPrint(message);
  } else {
    d.log(
      message,
      error: error,
      level: level,
      name: name,
      sequenceNumber: sequenceNumber,
      stackTrace: stackTrace,
      time: time,
      zone: zone,
    );
  }
}
