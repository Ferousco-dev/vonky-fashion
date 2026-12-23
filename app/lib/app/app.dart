import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/brand/colors.dart';
import '../data/drafts.dart';
import '../data/photo_files.dart';
import '../data/prefs.dart';
import '../data/store.dart';
import 'scope.dart';
import '../features/splash/splash.dart';
import '../features/auth/gate.dart';
import 'session.dart';
import 'themed.dart';

class VonkyApp extends StatelessWidget {
  const VonkyApp({
    super.key,
    required this.store,
    required this.files,
    required this.drafts,
    required this.prefs,
    this.session,
  });

  final Store store;
  final PhotoFiles files;
  final Drafts drafts;
  final Prefs prefs;
  final Session? session;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([session?.runner, session?.account.changed]),
    builder: (context, app) => AppScope(
      store: store,
      files: files,
      drafts: drafts,
      prefs: prefs,
      sync: session?.runner.value,
      account: session?.account,
      session: session,
      stamp: session?.account.changed.value ?? 0,
      child: app!,
    ),
    child: Themed(
      prefs: prefs,
      builder: (context, brightness) => MaterialApp(
        title: 'Vonky',
        debugShowCheckedModeBanner: false,
        // A transparent Material over every page gives all text the app's
        // style, so there are no yellow underlines anywhere.
        // "Reduce motion" in the app counts the same as the phone's own
        // setting, so every screen only has to ask one question.
        builder: (context, child) => ValueListenableBuilder(
          valueListenable: prefs.changed,
          builder: (context, _, _) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations:
                  MediaQuery.disableAnimationsOf(context) || prefs.reduceMotion,
            ),
            // Light clock and battery over a dark app, dark over a light one.
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: brightness == Brightness.dark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: Material(type: MaterialType.transparency, child: child),
            ),
          ),
        ),
        theme: ThemeData(
          fontFamily: 'Satoshi',
          brightness: brightness,
          colorScheme: ColorScheme.fromSeed(
            brightness: brightness,
            seedColor: VonkyColors.ink,
            primary: VonkyColors.ink,
            surface: VonkyColors.white,
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: VonkyColors.ink,
            selectionColor: VonkyColors.line,
            selectionHandleColor: VonkyColors.ink,
          ),
        ),
        home: const Splash(child: Gate()),
      ),
    ),
  );
}
