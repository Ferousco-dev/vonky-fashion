import 'package:flutter/foundation.dart';

/// True where the app draws its own plain controls in Google's style:
/// Android, and for now the desktop. False on iPhone, which gets Apple's.
/// A browser is plain too, even on an iPhone: Apple's own controls cannot
/// be drawn inside a web page.
bool get plainLook => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;
