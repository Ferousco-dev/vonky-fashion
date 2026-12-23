import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Hands a picture to the browser: its share sheet where there is one,
/// otherwise a download.
abstract final class PaperOut {
  /// Opens a web link in a new tab. Only web links are opened.
  static Future<bool> open(Uri link) async {
    if (link.scheme != 'https' && link.scheme != 'http') return false;
    web.window.open(link.toString(), '_blank', 'noopener');
    return true;
  }

  static Future<bool> send(Uint8List png, {required bool share}) async {
    final file = web.File(
      [png.toJS].toJS,
      'vonky-receipt.png',
      web.FilePropertyBag(type: 'image/png'),
    );
    final data = web.ShareData(files: [file].toJS);
    try {
      if (share && web.window.navigator.canShare(data)) {
        await web.window.navigator.share(data).toDart;
        return true;
      }
    } catch (_) {
      // Closed without sharing, or not allowed here: save it instead.
    }
    final link = web.URL.createObjectURL(file);
    web.HTMLAnchorElement()
      ..href = link
      ..download = 'vonky-receipt.png'
      ..click();
    web.URL.revokeObjectURL(link);
    return true;
  }
}
