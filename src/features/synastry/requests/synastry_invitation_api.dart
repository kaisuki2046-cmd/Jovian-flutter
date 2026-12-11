import '../../../shared/http/json_client.dart';
import '../model/synastry_invitation.dart';

class SynastryInvitationApi implements SynastryInviteGateway {
  const SynastryInvitationApi(
    this._http, {
    required this.currentIdentity,
    required this.readNativeSession,
  });

  final JsonHttpClient _http;
  final SynastryInviteIdentity? Function() currentIdentity;
  final Future<String?> Function() readNativeSession;

  Future<Map<String, Object?>> _request(
    List<String> path,
    Future<void> cancel, {
    Map<String, Object?>? body,
    Map<String, String>? query,
  }) async {
    final identity = currentIdentity();
    final token = await readNativeSession();
    if (identity == null || identity != currentIdentity() || token == null) {
      throw const JsonRequestError('account_session_required');
    }
    final result = await _http.request(
      ['synastry', 'invitations', ...path],
      body: body,
      query: query,
      headers: {
        'X-Synastry-Actor':
            '${identity.guest ? 'guest' : 'member'}:${identity.id}',
        'X-Account-Session': token,
      },
      cancel: cancel,
    );
    if (identity != currentIdentity()) {
      throw const JsonRequestError('account_changed');
    }
    return result;
  }

  @override
  Future<({List<SynastryInvitation> items, String? nextCursor})> list(
    String? cursor,
    Future<void> cancel,
  ) async {
    final result = await _request(
      const [],
      cancel,
      query: {if (cursor != null) 'cursor': cursor},
    );
    return (
      items: [
        for (final item in result['items'] as List)
          SynastryInvitation(item as Map<String, Object?>),
      ],
      nextCursor: result['nextCursor'] as String?,
    );
  }

  @override
  Future<SynastryInvitation> create(
    Map<String, Object?> body,
    Future<void> cancel,
  ) async => SynastryInvitation(await _request(const [], cancel, body: body));

  @override
  Future<SynastryInvitation> detail(
    SynastryInviteLink link,
    Future<void> cancel, {
    bool withReport = true,
  }) async => SynastryInvitation(
    await (link.external
        ? _request(
            ['link', 'detail'],
            cancel,
            body: {'token': link.value, if (!withReport) 'stateOnly': true},
          )
        : _request(
            [link.value],
            cancel,
            query: {if (!withReport) 'stateOnly': '1'},
          )),
  );

  @override
  Future<SynastryInvitation> act(
    SynastryInviteLink link,
    SynastryInviteAction action,
    Map<String, Object?> fields,
    Future<void> cancel,
  ) async => SynastryInvitation(
    await (link.external
        ? _request(
            ['link', action.name],
            cancel,
            body: {...fields, 'token': link.value},
          )
        : _request([link.value, action.name], cancel, body: fields)),
  );
}
