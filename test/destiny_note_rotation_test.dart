import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/features/destiny/view/destiny_dashboard.dart';
import '../src/features/fortune/model/fortune_note_content.dart';
import '../src/features/fortune/view/fortune_note_sheet.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('fortune notes advance after 15 seconds and wrap in order', (
    tester,
  ) async {
    await _mount(tester);
    _expectTopic(tester, FortuneNoteTopic.daily);

    for (final next in [
      FortuneNoteTopic.outfit,
      FortuneNoteTopic.wealth,
      FortuneNoteTopic.romance,
      FortuneNoteTopic.daily,
    ]) {
      final previous = _topic(tester);
      await tester.pump(const Duration(seconds: 14));
      _expectTopic(tester, previous);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      _expectTopic(tester, next);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('holding a note pauses rotation and dot selection restarts it', (
    tester,
  ) async {
    await _mount(tester);
    await tester.pump(const Duration(seconds: 14));
    final gesture = await tester.startGesture(tester.getCenter(_front));
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await gesture.cancel();

    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.tap(
      find.byKey(
        const ValueKey(('fortune-topic-dot', FortuneNoteTopic.wealth)),
      ),
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.wealth);
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.wealth);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.romance);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('leaving the foreground or opening a detail pauses rotation', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await _mount(tester, navigator: navigator);
    await tester.pump(const Duration(seconds: 14));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('详情页'))),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 20));
    expect(find.text('详情页'), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 14));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.outfit);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('no autoplay on inactive tabs or with reduced motion', (
    tester,
  ) async {
    await _mount(tester, active: false);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);

    await _mount(tester, reduceMotion: true);
    await tester.pump(const Duration(seconds: 20));
    _expectTopic(tester, FortuneNoteTopic.daily);
    await tester.tap(
      find.byKey(
        const ValueKey(('fortune-topic-dot', FortuneNoteTopic.outfit)),
      ),
    );
    await tester.pumpAndSettle();
    _expectTopic(tester, FortuneNoteTopic.outfit);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

final _front = find.byKey(const ValueKey('destiny-note-front'));

FortuneNoteTopic _topic(WidgetTester tester) => tester
    .widget<FortuneNoteSheet>(
      find.descendant(of: _front, matching: find.byType(FortuneNoteSheet)),
    )
    .topic;

void _expectTopic(WidgetTester tester, FortuneNoteTopic topic) =>
    expect(_topic(tester), topic);

Future<void> _mount(
  WidgetTester tester, {
  GlobalKey<NavigatorState>? navigator,
  bool active = true,
  bool reduceMotion = false,
}) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigator,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Scaffold(
        body: DestinyDashboard(
          motion: active,
          report: const SizedBox(),
          fortune: const SizedBox(),
          onOpenPeriod: null,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
