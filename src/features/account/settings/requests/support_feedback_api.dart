import '../../auth/requests/account_api.dart';
import '../model/support_feedback.dart';

Future<String> submitSupportFeedback(
  AccountApi account, {
  required String scope,
  required SupportFeedbackKind kind,
  required String detail,
  required bool Function() isCurrent,
}) async {
  // The server checks the expected identity against the cookie or bearer token.
  final response = await account.request(
    ['feedback'],
    authenticated: true,
    isCurrent: isCurrent,
    body: {'expectedScope': scope, 'kind': kind.wireValue, 'detail': detail},
  );
  if (response['id'] case final String id when id.isNotEmpty) return id;
  throw const FormatException('Invalid feedback receipt.');
}
