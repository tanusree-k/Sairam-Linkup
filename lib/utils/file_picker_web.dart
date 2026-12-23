// lib/utils/file_picker_web.dart
import 'dart:async';
import 'dart:js_interop';
import 'package:web/web.dart' as web;
import 'file_picker_helper.dart';

Future<PickedFileResult?> pickFile({bool imagesOnly = false}) {
  final completer = Completer<PickedFileResult?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = imagesOnly
        ? '.png,.jpg,.jpeg,.webp,image/png,image/jpeg,image/webp'
        : '.pdf,.png,.jpg,.jpeg,.webp,application/pdf,image/png,image/jpeg,image/webp';

  void completeOnce(PickedFileResult? result) {
    if (!completer.isCompleted) completer.complete(result);
  }

  input.onChange.listen((_) {
    final files = input.files;
    if (files == null || files.length == 0) {
      completeOnce(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      completeOnce(null);
      return;
    }

    final reader = web.FileReader();
    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      if (result == null) {
        completeOnce(null);
        return;
      }
      final buffer = (result as JSArrayBuffer).toDart;
      final bytes = buffer.asUint8List();
      final mime = file.type.isNotEmpty
          ? file.type
          : _inferMime(file.name);
      completeOnce(
        PickedFileResult(
          fileName: file.name,
          mimeType: mime,
          bytes: bytes,
        ),
      );
    });
    reader.readAsArrayBuffer(file);
  });

  input.click();
  return completer.future;
}

String _inferMime(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return 'application/pdf';
  if (lower.endsWith('.png')) return 'image/png';
  if (lower.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}
