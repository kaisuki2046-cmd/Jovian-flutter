import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jovian_destiny/jovian_destiny.dart';

import '../../../shared/http/json_client.dart';
import '../model/synastry_invitation.dart';
import 'synastry_page_controller.dart';

enum InviteScreen { records, compose, detail }

String inviteError(Object error) {
  final code = error is JsonRequestError ? error.code : null;
  return switch (code) {
    'account_session_required' || 'account_changed' => '当前会话已失效，请重新打开邀请。',
    'invite_account_ineligible' => '请先完成账号设置并确认所需协议。',
    'invite_not_found' => '邀请不存在或当前账号无法查看。',
    'invite_state_changed' => '邀请状态已经变化，请刷新后重试。',
    'complete_chart_required' ||
    'archive_version_unavailable' => '所选命盘不完整或版本已失效，请重新选择或填写出生资料。',
    'invite_ai_required' => '请先开启合盘 AI 授权并确认本次授权。',
    'invite_following_required' => '请从可联系的关注用户中选择邀请对象。',
    'invite_android_required' => '请在手机版木星环使用合盘邀请。',
    'invite_guest_nickname_required' => '请输入本次使用的昵称，最多 40 个字。',
    'invite_members_only' => '请登录后发起邀请或使用站内邀请。',
    'invite_applications_full' => '此邀请的申请人数已满。',
    'invalid_invite_channel' => '当前合盘服务暂未支持多人分享。',
    'external_invites_disabled' => '站外邀请暂未开放。',
    'invites_unavailable' ||
    'invite_generation_unavailable' => '合盘邀请服务暂不可用，请稍后重试。',
    _ => '暂时无法完成操作，请稍后重试。',
  };
}

class SynastryInvitationController extends ChangeNotifier {
  SynastryInvitationController(
    this.bindings, {
    required this.identity,
    this.calculate,
    required this.screen,
    this.link,
  });

  final SynastryInviteBindings bindings;
  final SynastryInviteIdentity identity;
  final SynastryChartReader? calculate;
  final _cancel = Completer<void>();
  final _records = <SynastryInvitation>[];
  final _following = <SynastryInviteContact>[];
  InviteScreen screen;
  SynastryInviteLink? link;
  SynastryInvitation? detail;
  List<SynastryInvitation> get records => _records;
  List<SynastryInviteContact> get following => _following;
  List<SynastryInviteArchive>? archives;
  String? followingCursor;
  String? recordsCursor;
  String? error;
  String? notice;
  bool needsAiPermission = false;
  bool busy = false;
  bool _refreshing = false;
  bool _foreground = true;
  int _revision = 0;

  bool get _valid =>
      !_cancel.isCompleted && bindings.currentIdentity() == identity;

  Future<void> init({SynastryInviteChannel? channel}) => switch (screen) {
    InviteScreen.detail => refresh(),
    InviteScreen.records => loadRecords(),
    InviteScreen.compose =>
      channel == SynastryInviteChannel.external
          ? Future<void>.value()
          : loadFollowing(),
  };

  Future<void> _perform(Future<void> Function() action) async {
    if (!_valid || busy) return;
    _revision++;
    busy = true;
    error = null;
    notice = null;
    needsAiPermission = false;
    notifyListeners();
    try {
      await action();
    } catch (exception) {
      error = inviteError(exception);
      needsAiPermission =
          exception is JsonRequestError &&
          exception.code == 'invite_ai_required';
    } finally {
      busy = false;
      if (_valid) notifyListeners();
    }
  }

  Future<void> refresh() async {
    final target = link;
    if (!_valid || !_foreground || busy || _refreshing || target == null)
      return;
    final revision = _revision;
    final cached = detail;
    _refreshing = true;
    try {
      final item = await bindings.gateway.detail(
        target,
        _cancel.future,
        withReport: cached?.report == null,
      );
      if (_valid && revision == _revision && _foreground) {
        detail =
            item.state == SynastryInviteState.ready &&
                item.id == cached?.id &&
                item.role == cached?.role &&
                cached?.report != null &&
                item.report == null
            ? cached
            : item;
        error = null;
        notifyListeners();
      }
    } catch (exception) {
      if (_valid && revision == _revision) {
        detail = null;
        error = inviteError(exception);
        notifyListeners();
      }
    } finally {
      _refreshing = false;
    }
  }

  void setForeground(bool active) {
    _foreground = active;
    if (!_valid) return;
    _revision++;
    if (!active && detail?.report != null) {
      detail = null;
      notifyListeners();
    }
    if (active && screen == InviteScreen.detail) unawaited(refresh());
  }

  Future<void> loadRecords({bool more = false}) => _perform(() async {
    final page = await bindings.gateway.list(
      more ? recordsCursor : null,
      _cancel.future,
    );
    if (!_valid) return;
    if (!more) _records.clear();
    _records.addAll(page.items);
    recordsCursor = page.nextCursor;
  });

  Future<void> loadFollowing({bool more = false}) => _perform(() async {
    final page = await bindings.loadFollowing(more ? followingCursor : null);
    if (!_valid) return;
    if (!more) _following.clear();
    final known = _following.map((entry) => entry.id).toSet();
    _following.addAll(page.items.where((entry) => known.add(entry.id)));
    followingCursor = page.nextCursor;
  });

  Future<void> loadArchives() => _perform(() async {
    final items = await bindings.loadArchives();
    if (_valid) archives = items;
  });

  Future<Map<String, Object?>> calculateChart(BirthProfile profile) async {
    final read = calculate;
    if (read == null) throw const JsonRequestError('complete_chart_required');
    final chart = await read(profile, _cancel.future);
    final bazi = chart['bazi'];
    final ziwei = chart['ziwei'];
    final western = chart['western'];
    if (!_valid ||
        bazi is! Map ||
        ziwei is! Map ||
        western is! Map ||
        [
          bazi,
          ziwei,
          western,
        ].any((section) => section['status'] != 'complete')) {
      throw const JsonRequestError('complete_chart_required');
    }
    return {
      'type': 'manual',
      'chart': {
        'bazi': Map<String, Object?>.from(bazi)..remove('luckContext'),
        'ziwei': ziwei,
        'western': western,
      },
    };
  }

  Future<void> open(SynastryInviteLink target) async {
    _revision++;
    screen = InviteScreen.detail;
    link = target;
    detail = null;
    error = null;
    notice = null;
    notifyListeners();
    await refresh();
  }

  Future<void> create({
    required SynastryInviteContact? recipient,
    required Map<String, Object?> chart,
  }) => _perform(() async {
    final item = await bindings.gateway.create({
      'channel': recipient == null ? 'share' : 'direct',
      if (recipient == null) 'aiConsent': true,
      if (recipient != null) 'recipient': recipient.id,
      'chart': {...chart, 'consent': true},
    }, _cancel.future);
    if (!_valid) return;
    screen = InviteScreen.detail;
    link = SynastryInviteLink.direct(item.id!);
    detail = item;
    if (recipient != null) await _send(item);
  });

  Future<void> _send(SynastryInvitation item) async {
    final recipient = item.directRecipient;
    final id = item.id;
    if (recipient == null || id == null) return;
    try {
      await bindings.sendDirect(recipient, SynastryInviteLink.message(id), id);
      if (_valid) notice = '邀请已发送到单聊。';
    } catch (_) {
      if (_valid) notice = '邀请已创建，单聊发送失败。可以重新发送。';
    }
  }

  Future<void> resend() => _perform(() async {
    final item = detail;
    if (item != null) await _send(item);
  });

  Future<void> act(
    SynastryInviteAction action, [
    Map<String, Object?> fields = const {},
  ]) => _perform(() async {
    final item = detail;
    final target = link;
    if (item == null || target == null) return;
    if (action == SynastryInviteAction.revoke) {
      detail = null;
      notifyListeners();
    }
    final id = item.id;
    final route = action == SynastryInviteAction.claim || id == null
        ? target
        : SynastryInviteLink.direct(id);
    final updated = await bindings.gateway.act(
      route,
      action,
      fields,
      _cancel.future,
    );
    if (_valid && _foreground) detail = updated;
    if (_valid &&
        updated.id != null &&
        (updated.role == SynastryInviteRole.owner ||
            updated.role == SynastryInviteRole.recipient)) {
      link = SynastryInviteLink.direct(updated.id!);
    }
  });

  @override
  void dispose() {
    _cancel.complete();
    super.dispose();
  }
}
