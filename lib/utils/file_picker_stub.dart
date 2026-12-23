// lib/utils/file_picker_stub.dart
import 'file_picker_helper.dart';

Future<PickedFileResult?> pickFile({bool imagesOnly = false}) async {
  // Non-web fallback: file picking is handled via browser file input on web.
  return null;
}
