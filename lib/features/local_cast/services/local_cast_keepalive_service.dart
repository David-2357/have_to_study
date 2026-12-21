import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LocalCastKeepaliveService {
  static const MethodChannel _channel = MethodChannel(
    'com.havetostudy.have_to_study/local_cast_service',
  );

  static Future<void> Function()? _onStopRequested;
  static bool _handlerBound = false;

  const LocalCastKeepaliveService._();

  static bool get _isAndroidNative => !kIsWeb && Platform.isAndroid;

  static void bindOnStopRequested(Future<void> Function() callback) {
    _onStopRequested = callback;
    if (!_isAndroidNative || _handlerBound) return;
    _handlerBound = true;
    try {
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onStopRequested') {
          await _onStopRequested?.call();
        }
      });
    } catch (_) {}
  }

  static Future<void> startOrUpdate({
    required String title,
    required String body,
    required String stopLabel,
  }) async {
    if (!_isAndroidNative) return;
    try {
      await _channel.invokeMethod<void>('startOrUpdateService', {
        'title': title,
        'body': body,
        'stopLabel': stopLabel,
      });
    } catch (_) {
      // Safe no-op in widget/unit tests or unsupported hosts.
    }
  }

  static Future<void> stop() async {
    if (!_isAndroidNative) return;
    try {
      await _channel.invokeMethod<void>('stopService');
    } catch (_) {}
  }
}
