import 'package:flutter/foundation.dart';

mixin DebugLogger {
  String get logTag;

  void debugLog(String message) {
    if (kDebugMode) {
      debugPrint('[$logTag] $message');
    }
  }
}
