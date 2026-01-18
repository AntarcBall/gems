import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NativeBridge {
  static const _channel = MethodChannel('app.channel.analyze');

  Future<String?> getSharedText() async {
    try {
      final String? text = await _channel.invokeMethod('getSharedText');
      return text;
    } on PlatformException catch (e) {
      debugPrint("Failed to get shared text: '${e.message}'.");
      return null;
    }
  }

  Future<String?> getSharedSource() async {
    try {
      final String? source = await _channel.invokeMethod('getSharedSource');
      return source;
    } on PlatformException catch (e) {
      debugPrint("Failed to get shared source: '${e.message}'.");
      return null;
    }
  }
}
