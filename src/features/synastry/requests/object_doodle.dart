import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ObjectDoodle {
  const ObjectDoodle(this.image, this.title, this.setup, this.punch);
  final Uint8List image;
  final String title, setup, punch;
}

class DoodleFailure implements Exception {
  const DoodleFailure(this.message);
  final String message;
}

// This endpoint belongs to the app. No provider credentials go in a build.
Uri? doodleEndpoint() {
  const configured = String.fromEnvironment('JOVIAN_DOODLE_URL');
  if (configured.isEmpty &&
      (!kIsWeb || !['https', 'http'].contains(Uri.base.scheme)))
    return null;
  final url = configured.isEmpty
      ? Uri.base.resolve('/api/doodle')
      : Uri.tryParse(configured);
  if (url == null || !url.hasAuthority || url.userInfo.isNotEmpty) return null;
  if (url.scheme == 'https' ||
      (url.scheme == 'http' &&
          ['localhost', '127.0.0.1', '10.0.2.2'].contains(url.host)))
    return url;
  return null;
}

Future<ObjectDoodle> requestObjectDoodle(
  http.Client client,
  Uri endpoint,
  Uint8List bytes,
) async {
  final mime = switch (bytes) {
    [255, 216, 255, ...] => 'image/jpeg',
    [137, 80, 78, 71, ...] => 'image/png',
    [82, 73, 70, 70, _, _, _, _, 87, 69, 66, 80, ...] => 'image/webp',
    _ => throw const DoodleFailure('请换一张 JPG、PNG 或 WebP 照片。'),
  };
  final response = await client
      .post(
        endpoint,
        headers: {'Content-Type': mime, 'X-Jovian-Photo': 'photo-to-doodle'},
        body: bytes,
      )
      .timeout(const Duration(seconds: 370));
  if (response.statusCode == 404 || response.statusCode == 405)
    throw const DoodleFailure('此版本未连接手绘服务。');
  final data =
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  if (response.statusCode != 200) {
    throw DoodleFailure(switch (data['error']) {
      'not_configured' || 'access_denied' => '手绘服务尚未配置或没有权限，请联系服务管理员。',
      'busy' || 'quota' => '手绘服务暂时繁忙，请稍后重试。',
      'no_object' || 'review_failed' => '没能画准这件物品，试试换张主体更清楚的照片。',
      _ => '手绘生成失败，请稍后重试。',
    });
  }
  final uri = UriData.parse(data['art'] as String);
  if (uri.mimeType != 'image/png') throw const FormatException();
  return ObjectDoodle(
    uri.contentAsBytes(),
    data['title'] as String,
    data['setup'] as String,
    data['punch'] as String,
  );
}

// Keep the last drawing only while its item is selected. Identical names do not
// identify photos, and closing/reopening the result must not incur another edit.
class DoodleSession {
  DoodleSession({this.clientFactory = http.Client.new});
  final http.Client Function() clientFactory;
  http.Client? _client;
  Future<ObjectDoodle>? _future;
  Uint8List? _photo;

  void retain(Uint8List? photo) {
    if (identical(photo, _photo)) return;
    _client?.close();
    _client = null;
    _future = null;
    _photo = photo;
  }

  Future<ObjectDoodle> load(
    Uint8List bytes, {
    bool retry = false,
    Uri? endpoint,
  }) {
    retain(bytes);
    if (!retry && _future != null) return _future!;
    final url = endpoint ?? doodleEndpoint();
    if (url == null) return Future.error(const DoodleFailure('此版本未连接手绘服务。'));
    _client?.close();
    final client = _client = clientFactory();
    return _future = requestObjectDoodle(client, url, bytes).whenComplete(() {
      client.close();
      if (identical(_client, client)) _client = null;
    });
  }
}
