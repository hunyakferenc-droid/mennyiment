import 'dart:typed_data' show BytesBuilder;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Keeps a bounded, resized copy of the selected still without source metadata.
Future<Uint8List?> pickLocalStill({
  int edge = 320,
  int resultLimit = 420000,
}) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: ['png', 'jpg', 'jpeg', 'webp'],
  );
  if (file == null) return null;
  const inputLimit = 8 * 1024 * 1024;
  final size = await file.length();
  if (size != null && size > inputLimit) {
    throw const FormatException('Image too large');
  }
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in file.readAsByteStream()) {
    if (bytes.length + chunk.length > inputLimit) {
      throw const FormatException('Image too large');
    }
    bytes.add(chunk);
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes.takeBytes());
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (width, height) {
      final maxDimension = width > height ? width : height;
      if (maxDimension > 4096 || width * height > 12000000) {
        throw const FormatException('Image dimensions too large');
      }
      return ui.TargetImageSize(
        width: (width * edge / maxDimension).round().clamp(1, width),
        height: (height * edge / maxDimension).round().clamp(1, height),
      );
    },
  );
  try {
    if (codec.frameCount != 1) {
      throw const FormatException('A still image is required');
    }
    final frame = await codec.getNextFrame();
    try {
      final png = await frame.image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null || png.lengthInBytes > resultLimit) {
        throw const FormatException('Image output too large');
      }
      return png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes);
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
