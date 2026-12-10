import 'package:web/web.dart' as web;

Future<void> openSynastryWebLink(Uri uri) async {
  final link = web.HTMLAnchorElement()
    ..href = uri.toString()
    ..target = '_blank'
    ..rel = 'noopener noreferrer';
  link.click();
}
