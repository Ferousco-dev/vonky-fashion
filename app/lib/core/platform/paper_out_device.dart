import 'package:flutter/services.dart';

/// Hands a picture to the phone's own print and share sheets.
abstract final class PaperOut {
  static const _channel = MethodChannel('vonky/paper');

  /// Opens a web link in the device's browser. Only web links are opened.
  static Future<bool> open(Uri link) async {
    if (link.scheme != 'https' && link.scheme != 'http') return false;
    try {
      await _channel.invokeMethod<void>('open', link.toString());
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// False when the phone could not open the sheet.
  static Future<bool> send(Uint8List png, {required bool share}) async {
    try {
      await _channel.invokeMethod<void>(share ? 'share' : 'print', png);
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
