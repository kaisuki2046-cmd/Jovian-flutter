import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../src/features/social/control/message_workspace_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'deletion drains writes and removes only this member’s message files',
    () async {
      final dir = await Directory.systemTemp.createTemp('message-deletion-');
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getApplicationSupportDirectory');
        return dir.path;
      });
      addTearDown(() async {
        messenger.setMockMethodCallHandler(channel, null);
        await dir.delete(recursive: true);
      });

      final file = File('${dir.path}/jovian.messages.v1.alice.json');
      final staged = File('${file.path}.tmp');
      final other = File('${dir.path}/jovian.messages.v1.bob.json');
      await other.writeAsString('keep');
      await file.writeAsString('{}');
      final inbox = MessageWorkspaceController('alice');
      inbox.setAvatar(Uint8List.fromList([1, 2, 3]));
      inbox.setAvatar(Uint8List.fromList([4, 5, 6]));
      inbox.dispose();
      await clearMemberMessageSettings('alice');
      expect(await file.exists(), isFalse);
      expect(await staged.exists(), isFalse);
      await staged.writeAsString('interrupted write');
      await clearMemberMessageSettings('alice');
      await clearMemberMessageSettings('alice');
      expect(await staged.exists(), isFalse);
      expect(await other.readAsString(), 'keep');
    },
  );
}
