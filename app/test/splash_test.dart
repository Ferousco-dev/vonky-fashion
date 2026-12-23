import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vonky_measure/app/tabs.dart';
import 'package:vonky_measure/core/brand/mark.dart';
import 'package:vonky_measure/features/splash/splash.dart';

Widget _app({bool calm = false}) => MaterialApp(
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: calm),
    child: child!,
  ),
  home: const Splash(child: Text('home page')),
);

void main() {
  setUp(() => coveringTabs.value = 0);

  testWidgets('the splash hides the tab bar, then gets out of the way', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    expect(coveringTabs.value, 1);
    expect(find.byKey(Splash.cover), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump();
    expect(find.byKey(Splash.cover), findsNothing);
    expect(find.text('home page'), findsOneWidget);
    expect(coveringTabs.value, 0);
  });

  testWidgets('a tap skips the splash, and a second tap does no harm', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    expect(find.byKey(Splash.cover), findsNothing);
    await tester.tapAt(const Offset(200, 300));
    await tester.pump(const Duration(seconds: 2));
    expect(coveringTabs.value, 0);
  });

  testWidgets('with reduced motion it is short and nothing moves', (
    tester,
  ) async {
    await tester.pumpWidget(_app(calm: true));
    final before = tester.getCenter(find.byType(VonkyMark));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getCenter(find.byType(VonkyMark)), before);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.byKey(Splash.cover), findsNothing);
    expect(coveringTabs.value, 0);
  });

  testWidgets('closing the app mid-splash still lets the tab bar back', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(const SizedBox());
    expect(coveringTabs.value, 0);
  });
}
