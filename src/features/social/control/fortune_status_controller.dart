import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../account/account.dart';
import '../model/fortune_status.dart';
import '../requests/social_api.dart';

class FortuneStatusController {
  FortuneStatusController(this._account) : _member = _account?.socialMemberId;

  final AccountController? _account;
  final String? _member;
  static const _previewKey = 'jovian-fortune-status-preview';
  static const _storage = FlutterSecureStorage();
  bool get preview => _member == null;
  bool get current => _member == _account?.socialMemberId;

  Future<FortuneStatus?> load() async {
    if (!current) throw StateError('Session changed');
    if (!preview) return SocialApi(_account!, _member!).fortuneStatus();
    final saved = await _storage.read(key: _previewKey);
    return saved == null ? null : FortuneStatus.parse(jsonDecode(saved));
  }

  Future<void> save(FortuneStatus? status) async {
    if (!current || status?.active == false) throw StateError('Status expired');
    if (preview) {
      if (status == null) {
        await _storage.delete(key: _previewKey);
      } else {
        await _storage.write(
          key: _previewKey,
          value: jsonEncode(status.toJson()),
        );
      }
      return;
    }
    final saved = await SocialApi(
      _account!,
      _member!,
    ).fortuneStatus(update: status?.toJson() ?? {'clear': true});
    if ((saved == null) != (status == null)) throw const FormatException();
  }
}
