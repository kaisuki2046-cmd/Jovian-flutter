import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:image/image.dart' as image;

import '../../account/profile/control/profile_photo.dart';

Future<Uint8List?> pickSynastryBookPhoto({required bool fullCover}) async {
  final picked = await selectProfilePhoto();
  return picked == null ? null : _bookThumbnail(picked, fullCover: fullCover);
}

Future<Uint8List> thumbnailSynastryBookPhoto(Uint8List bytes) async =>
    _bookThumbnail(await decodeProfilePhoto(bytes));

Future<Uint8List> _bookThumbnail(
  ui.Image photo, {
  bool fullCover = false,
}) async {
  try {
    const width = 320;
    final height = fullCover ? 426 : width;
    final ratio = width / height;
    final cropWidth = math.min(photo.width.toDouble(), photo.height * ratio);
    final crop = ui.Rect.fromCenter(
      center: ui.Offset(photo.width / 2, photo.height / 2),
      width: cropWidth,
      height: cropWidth / ratio,
    );
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      photo,
      crop,
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    try {
      final thumbnail = await picture.toImage(width, height);
      try {
        final bytes = await thumbnail.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        if (bytes == null)
          throw const FormatException('Could not decode photo.');
        return image.encodeJpg(
          image.Image.fromBytes(
            width: width,
            height: height,
            bytes: bytes.buffer,
            bytesOffset: bytes.offsetInBytes,
            numChannels: 4,
          ),
          quality: 84,
        );
      } finally {
        thumbnail.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    photo.dispose();
  }
}
