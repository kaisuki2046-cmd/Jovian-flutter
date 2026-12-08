import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/widgets.dart';

const synastryInviteMessageLead = '我邀请你一起合盘。';
const _externalInviteLead = '我邀请你一起合盘，点这里查看邀请。';
final _inviteId = RegExp(r'^[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}$');
final _inviteToken = RegExp(r'^[A-Za-z0-9_-]{43}$');

// Invitation requests share native account sessions on both mobile platforms.
bool get supportsSynastryInvitations =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class SynastryInviteLink {
  const SynastryInviteLink.direct(this.value) : external = false;
  const SynastryInviteLink.external(this.value) : external = true;

  final String value;
  final bool external;

  @override
  bool operator ==(Object other) =>
      other is SynastryInviteLink &&
      value == other.value &&
      external == other.external;

  @override
  int get hashCode => Object.hash(value, external);

  static String message(String id) =>
      '$synastryInviteMessageLead\njovian://synastry/invite/$id';

  static String externalMessage(Uri link) => '$_externalInviteLead\n$link';

  static SynastryInviteLink? fromPastedText(
    String text, {
    Uri? externalOrigin,
  }) {
    final lines = text.trim().split('\n');
    if (lines.length == 2 && lines.first.trim() == _externalInviteLead) {
      final link = parse(lines.last, externalOrigin: externalOrigin);
      return link?.external == true ? link : null;
    }
    return parse(text, externalOrigin: externalOrigin);
  }

  static SynastryInviteLink? fromMessage(String body) {
    final lines = body.split('\n');
    final link = lines.length == 2 && lines.first == synastryInviteMessageLead
        ? parse(lines.last)
        : null;
    return link != null && body == message(link.value) ? link : null;
  }

  static SynastryInviteLink? parse(String text, {Uri? externalOrigin}) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      return null;
    }
    final parts = uri.pathSegments;
    if (uri.scheme == 'jovian' &&
        uri.host == 'synastry' &&
        !uri.hasPort &&
        parts.length == 2 &&
        parts[0] == 'invite' &&
        _inviteId.hasMatch(parts[1])) {
      return SynastryInviteLink.direct(parts[1]);
    }
    if (uri.scheme == 'https' &&
        externalOrigin != null &&
        uri.origin == externalOrigin.origin &&
        parts.length == 3 &&
        parts[0] == 'invites' &&
        parts[1] == 'synastry' &&
        _inviteToken.hasMatch(parts[2])) {
      return SynastryInviteLink.external(parts[2]);
    }
    return null;
  }
}

class SynastryInviteContact {
  const SynastryInviteContact(this.id, this.name);
  final String id;
  final String name;
}

class SynastryInviteContacts {
  const SynastryInviteContacts(this.items, {this.nextCursor});
  final List<SynastryInviteContact> items;
  final String? nextCursor;
}

class SynastryInviteArchive {
  const SynastryInviteArchive({
    required this.archiveId,
    required this.snapshotId,
    required this.label,
  });

  final String archiveId;
  final String snapshotId;
  final String label;
}

enum SynastryInviteState {
  pending('等待接受'),
  active('准备合盘'),
  generating('正在生成报告'),
  ready('报告已完成'),
  declined('已拒绝'),
  cancelled('已取消'),
  expired('邀请已过期'),
  revoked('授权已撤回'),
  closed('邀请已失效');

  const SynastryInviteState(this.label);
  final String label;
}

enum SynastryInviteRole { owner, recipient, applicant, visitor }

typedef SynastryInviteIdentity = ({String id, bool guest});

enum SynastryInviteChannel { direct, external }

class SynastryInvitation {
  SynastryInvitation(Map<String, Object?> json)
    : id = json['id'] as String?,
      state = SynastryInviteState.values.byName(json['state'] as String),
      role = SynastryInviteRole.values.byName(json['role'] as String),
      external = json['channel'] == 'external',
      shareLink = json['shareLink'] == true,
      sharedPair = json['sharedPair'] == true,
      counterpart = json['counterpart'] as String?,
      expiresAt = DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      link = json['link'] is String
          ? Uri.tryParse(json['link'] as String)
          : null,
      directRecipient = json['directRecipient'] as String?,
      ownChart = json['ownChart'] == true,
      otherChart = json['otherChart'] == true,
      ownAi = json['ownAi'] == true,
      otherAi = json['otherAi'] == true,
      aiAvailable = json['aiAvailable'] == true,
      generationFailed = json['generationFailed'] == true,
      generationBusy = json['generationBusy'] == true,
      report = (json['report'] as Map<String, Object?>?)
          ?.cast<String, String>(),
      basis = json['basis'] as Map<String, Object?>? ?? const {},
      applicants = [
        for (final value in json['applicants'] as List? ?? const [])
          SynastryInviteContact(value['id'] as String, value['name'] as String),
      ];

  final String? id;
  final SynastryInviteState state;
  final SynastryInviteRole role;
  final bool external;
  // New links and the result for one recipient use different actions.
  final bool shareLink;
  final bool sharedPair;
  final String? counterpart;
  final DateTime? expiresAt;
  final Uri? link;
  final String? directRecipient;
  final bool ownChart;
  final bool otherChart;
  final bool ownAi;
  final bool otherAi;
  final bool aiAvailable;
  final bool generationFailed;
  final bool generationBusy;
  final Map<String, String>? report;
  final Map<String, Object?> basis;
  final List<SynastryInviteContact> applicants;
}

enum SynastryInviteAction {
  accept,
  approve,
  cancel,
  decline,
  chart,
  authorize,
  generate,
  revoke,
  claim,
}

abstract interface class SynastryInviteGateway {
  Future<({List<SynastryInvitation> items, String? nextCursor})> list(
    String? cursor,
    Future<void> cancel,
  );
  Future<SynastryInvitation> create(
    Map<String, Object?> body,
    Future<void> cancel,
  );
  Future<SynastryInvitation> detail(
    SynastryInviteLink link,
    Future<void> cancel, {
    bool withReport = true,
  });
  Future<SynastryInvitation> act(
    SynastryInviteLink link,
    SynastryInviteAction action,
    Map<String, Object?> fields,
    Future<void> cancel,
  );
}

class SynastryInviteBindings {
  const SynastryInviteBindings({
    required this.gateway,
    required this.sessionChanges,
    required this.currentIdentity,
    required this.loadFollowing,
    required this.loadArchives,
    required this.sendDirect,
    this.openSignIn,
    this.openGuest,
    this.openAiSettings,
    this.externalOrigin,
    this.shareExternal,
  });

  final SynastryInviteGateway gateway;
  final Listenable sessionChanges;
  final SynastryInviteIdentity? Function() currentIdentity;
  final Future<SynastryInviteContacts> Function(String? cursor) loadFollowing;
  final Future<List<SynastryInviteArchive>> Function() loadArchives;
  final Future<void> Function(String recipient, String body, String nonce)
  sendDirect;
  final Future<void> Function(BuildContext context)? openSignIn;
  final Future<void> Function(BuildContext context)? openGuest;
  final Future<void> Function(BuildContext context)? openAiSettings;
  final Uri? externalOrigin;
  final Future<void> Function(String text)? shareExternal;

  bool get canShareExternal => externalOrigin != null && shareExternal != null;
}
