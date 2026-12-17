import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// Store the rendered PNG separately from the small, searchable report index.
// Cache.put uses a synthetic key and never sends the picture over the network.
Future<web.Cache> _cache(String key) => web.window.caches.open(key).toDart;
JSString _url(String id) => '/playful-art/$id'.toJS;

Future<void> storeDrawing(String key, String id, Uint8List png) async {
  final cache = await _cache(key);
  await cache.put(_url(id), web.Response(png.toJS)).toDart;
}

Future<Uint8List> loadDrawing(String key, String id) async {
  final cache = await _cache(key);
  final response = await cache.match(_url(id)).toDart;
  if (response == null) throw StateError('Missing illustration');
  return (await response.arrayBuffer().toDart).toDart.asUint8List();
}

Future<void> deleteDrawing(String key, String id) async {
  final cache = await _cache(key);
  await cache.delete(_url(id)).toDart;
}

Future<void> clearDrawings(String key) async {
  await web.window.caches.delete(key).toDart;
}
