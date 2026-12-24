import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../src/ui/interpretation_notice.dart';

void main() {
  testWidgets('feedback copies only the public email on a narrow screen', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final copies = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copies.add(call.arguments);
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: InterpretationNotice())),
    );
    expect(find.textContaining('AI 生成'), findsOneWidget);
    await tester.tap(find.text('反馈与举报'));
    await tester.pumpAndSettle();
    expect(find.text('info@jovianring.com'), findsOneWidget);
    expect(copies, isEmpty);
    await tester.tap(find.text('复制邮箱地址'));
    await tester.pumpAndSettle();
    expect(copies, [
      {'text': 'info@jovianring.com'},
    ]);
    expect(find.text('已复制邮箱地址'), findsOneWidget);
  });
}
