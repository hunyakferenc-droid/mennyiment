import 'dart:typed_data' show BytesBuilder;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

/// Decodes locally, bounds the pixel allocation and strips the source metadata.
Future<Uint8List?> pickLocalStill({
  int edge = 420,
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
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final maxDimension = descriptor.width > descriptor.height
          ? descriptor.width
          : descriptor.height;
      if (maxDimension > 4096 ||
          descriptor.width * descriptor.height > 12000000) {
        throw const FormatException('Image dimensions too large');
      }
      final codec = await descriptor.instantiateCodec(
        targetWidth: (descriptor.width * edge / maxDimension).round().clamp(
          1,
          descriptor.width,
        ),
        targetHeight: (descriptor.height * edge / maxDimension).round().clamp(
          1,
          descriptor.height,
        ),
      );
      try {
        final frame = await codec.getNextFrame();
        try {
          final png = await frame.image.toByteData(
            format: ui.ImageByteFormat.png,
          );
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
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}
