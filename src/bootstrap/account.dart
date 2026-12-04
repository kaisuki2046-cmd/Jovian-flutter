import 'package:flutter/foundation.dart';

import '../features/account/account.dart';
import '../features/destiny/destiny.dart' show clearLocalDestinyBirthProfile;
import '../features/divination/divination.dart'
    show clearMemberReadingData, memberReadingTokens;
import '../features/synastry/model/synastry_archive_favorites.dart'
    show clearMemberSynastryFavorites;
import '../features/synastry/model/synastry_book_art.dart'
    show clearMemberSynastryBookArt;
import '../features/synastry/model/synastry_sample_archive.dart'
    show clearMemberSynastrySamples;
import '../shared/http/credentialed_client.dart'
    if (dart.library.js_interop) '../shared/http/credentialed_client_web.dart';
import '../shared/http/json_client.dart';
import '../shared/http/service_endpoint.dart';

AccountController? configureAccount({
  String value = ServiceEnvironment.account,
}) {
  final base = serviceEndpoint(value, 'ACCOUNT_API_URL');
  if (base == null) return null;
  final account = AccountApi(
    JsonHttpClient(
      base: base,
      client: createCredentialedClient(),
      timeout: const Duration(seconds: 20),
    ),
    nativeSession: kIsWeb
        ? null
        : SecureNativeSession('jovian.account.v1.$base'),
  );
  return AccountController(
    account,
    AgreementsApi(account),
    deletionDevice: AccountDeletionDevice(
      receipts: SecureDeletionReceiptStorage(
        'jovian.account.deletion.v1.$base',
      ),
      legacyReadingTokens: memberReadingTokens,
      clearMemberData: (owner) async {
        await Future.wait([
          clearMemberReadingData(owner),
          clearLocalDestinyBirthProfile(owner),
          clearMemberProfileAvatar(owner),
          clearMemberProfileDetails(owner),
          clearMemberSynastryBookArt(owner),
          clearMemberSynastrySamples(owner),
          clearMemberSynastryFavorites(owner),
        ]);
      },
    ),
  );
}
