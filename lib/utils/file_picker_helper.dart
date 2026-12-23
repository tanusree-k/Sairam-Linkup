// lib/utils/file_picker_helper.dart
import 'dart:typed_data';
import 'file_picker_stub.dart' if (dart.library.js_interop) 'file_picker_web.dart' as impl;

class PickedFileResult {
  final String fileName;
  final String mimeType;
  final Uint8List bytes;

  const PickedFileResult({
    required this.fileName,
    required this.mimeType,
    required this.bytes,
  });

  int get sizeBytes => bytes.length;
}

Future<PickedFileResult?> pickDocumentFile({bool imagesOnly = false}) {
  return impl.pickFile(imagesOnly: imagesOnly);
}
