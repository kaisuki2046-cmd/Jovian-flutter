import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../features/account/account.dart';
import '../features/social/social.dart';
import '../features/synastry/requests/synastry_summary_api.dart';
import '../features/synastry/synastry.dart';
import '../shared/local_compute/local_compute.dart';
import '../shared/http/credentialed_client.dart'
    if (dart.library.js_interop) '../shared/http/credentialed_client_web.dart';
import '../shared/http/json_client.dart';
import '../shared/http/service_endpoint.dart';

const _compute = LocalCompute();
const _inviteChannel = MethodChannel('jovian/synastry_invite');

Uri? get synastryExternalOrigin {
  final uri = Uri.tryParse(
    const String.fromEnvironment('SYNASTRY_INVITE_PUBLIC_ORIGIN'),
  );
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.authority.contains('@') ||
      (uri.path.isNotEmpty && uri.path != '/') ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.port != 443)
    return null;
  return Uri.parse(uri.origin);
}

Uri? get synastryInstallUrl => _httpsInstallUrl(
  const String.fromEnvironment('SYNASTRY_INVITE_INSTALL_URL'),
);

Uri? get synastryIosInstallUrl => _httpsInstallUrl(
  const String.fromEnvironment('SYNASTRY_INVITE_IOS_INSTALL_URL'),
);

Uri? _httpsInstallUrl(String value) {
  final uri = Uri.tryParse(value);
  return uri != null &&
          uri.scheme == 'https' &&
          uri.host.isNotEmpty &&
          !uri.authority.contains('@')
      ? uri
      : null;
}

({SynastryInviteBindings bindings, VoidCallback close})?
configureSynastryInvitations({
  required AccountController account,
  required Future<void> Function(BuildContext) openSignIn,
  required Future<void> Function(BuildContext) openGuest,
  required Future<void> Function(BuildContext) openAiSettings,
  String value = ServiceEnvironment.synastry,
}) {
  if (!supportsSynastryInvitations ||
      !const bool.fromEnvironment(
        'SYNASTRY_INVITE_ENABLED',
        defaultValue: true,
      ))
    return null;
  final base = serviceEndpoint(value, 'SYNASTRY_REPORT_URL');
  if (base == null) return null;
  final client = createCredentialedClient();
  final origin = synastryExternalOrigin;
  SynastryInviteIdentity? currentIdentity() {
    final session = account.authorizedSession;
    if (account.sessionChanging || session == null) return null;
    return (id: session.id, guest: session.kind.name == 'guest');
  }

  String requireMember([String? expected]) {
    final member = account.memberId;
    if (account.sessionChanging ||
        member == null ||
        (expected != null && member != expected)) {
      throw const JsonRequestError('account_changed', status: 401);
    }
    return member;
  }

  return (
    close: client.close,
    bindings: SynastryInviteBindings(
      gateway: SynastryInvitationApi(
        JsonHttpClient(base: base, client: client),
        currentIdentity: currentIdentity,
        readNativeSession: account.readNativeSession,
      ),
      sessionChanges: account,
      currentIdentity: currentIdentity,
      loadFollowing: (cursor) async {
        final member = requireMember();
        final social = SocialController.forMember(account, member);
        final page = await social.listPage(
          SocialList.following,
          before: cursor,
        );
        requireMember(member);
        return SynastryInviteContacts([
          for (final profile in page.items)
            if (profile.relation.follows && profile.relation.followedBy)
              SynastryInviteContact(profile.id, profile.name),
        ], nextCursor: page.next);
      },
      loadArchives: () async {
        final member = requireMember();
        final items = <SynastryInviteArchive>[];
        String? cursor;
        do {
          final page = await account.reports.list(
            member,
            ReportKind.destiny,
            before: cursor,
          );
          requireMember(member);
          for (final entry in page.entries) {
            Map<String, Object?> result;
            try {
              result = await account.reports.synastrySnapshot(
                member,
                snapshotId: entry.id,
              );
            } on JsonRequestError catch (error) {
              requireMember(member);
              if (error.status == 404) continue;
              rethrow;
            }
            requireMember(member);
            if (result
                case {'status': 'available', 'snapshot': final Map snapshot}
                when snapshot['archiveId'] == entry.id &&
                    snapshot['snapshotId'] == entry.id &&
                    snapshot['timeKnown'] == true &&
                    const ['bazi', 'ziwei', 'western'].every(
                      (system) => switch (snapshot[system]) {
                        {'status': 'complete'} => true,
                        _ => false,
                      },
                    )) {
              final date = entry.calculatedAt
                  .toLocal()
                  .toIso8601String()
                  .split('T')
                  .first;
              items.add(
                SynastryInviteArchive(
                  archiveId: entry.id,
                  snapshotId: entry.id,
                  label: '$date · ${entry.title}',
                ),
              );
            }
          }
          cursor = page.nextCursor;
        } while (cursor != null);
        return items;
      },
      sendDirect: (recipient, body, nonce) async {
        final member = requireMember();
        final social = SocialController.forMember(account, member);
        final profile = await social.profile(recipient);
        requireMember(member);
        final thread = await social.openDirectChat(profile);
        requireMember(member);
        // The social API uses a 22-character key. Preserve all 128 UUID bits.
        final hex = nonce.replaceAll('-', '');
        final bytes = [
          for (var i = 0; i < hex.length; i += 2)
            int.parse(hex.substring(i, i + 2), radix: 16),
        ];
        await social.sendMessage(
          thread.id,
          body: body,
          nonce: base64UrlEncode(bytes).replaceAll('=', ''),
        );
        requireMember(member);
      },
      openSignIn: openSignIn,
      openGuest: openGuest,
      openAiSettings: openAiSettings,
      externalOrigin: origin,
      shareExternal: origin != null
          ? (text) async {
              // Android and iOS use the same verified message in their share sheets.
              if (SynastryInviteLink.fromPastedText(
                        text,
                        externalOrigin: origin,
                      )?.external !=
                      true ||
                  await _inviteChannel.invokeMethod<bool>('share', text) !=
                      true) {
                throw PlatformException(code: 'synastry_share_unavailable');
              }
            }
          : null,
    ),
  );
}

SynastryChartReader? configureSynastryChart() => _compute.isAvailable
    ? (profile, cancel) =>
          _compute.calculateManualSubjectChart(profile.toJson(), cancel: cancel)
    : null;

SynastryComparisonReader? configureSynastryComparison() => _compute.isAvailable
    ? (a, b, cancel) => _compute.compareSynastry(a, b, cancel: cancel)
    : null;

SynastrySummaryReader? configureSynastrySummary({
  String value = ServiceEnvironment.synastry,
  Future<String?> Function()? readNativeSession,
}) {
  final base = serviceEndpoint(value, 'SYNASTRY_REPORT_URL');
  if (base == null) return null;
  return (request, isCurrent, cancel) async {
    final api = SynastrySummaryApi(
      JsonHttpClient(
        base: base,
        client: createCredentialedClient(),
        timeout: const Duration(seconds: 130),
      ),
      readNativeSession: kIsWeb ? null : readNativeSession,
    );
    try {
      return await api.summarize(request, isCurrent: isCurrent, cancel: cancel);
    } finally {
      api.close();
    }
  };
}
