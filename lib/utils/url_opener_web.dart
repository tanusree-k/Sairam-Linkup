// lib/utils/url_opener_web.dart
import 'package:web/web.dart' as web;

Future<bool> openUrl(String url) async {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    return false;
  }
  web.window.open(trimmed, '_blank', 'noopener,noreferrer');
  return true;
}
