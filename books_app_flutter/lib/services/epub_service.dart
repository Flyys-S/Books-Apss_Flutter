import 'dart:io';
import 'package:epubx/epubx.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EpubDownloadProgress {
  final int received;
  final int total;
  EpubDownloadProgress(this.received, this.total);
  double get fraction => total > 0 ? (received / total).clamp(0.0, 1.0) : 0.0;
  int get percent => (fraction * 100).round();
}

class EpubService {
  static const String _prefKeyPrefix = 'epub_cached_';

  /// Returns the local file path for a cached EPUB, null if not cached.
  static Future<File?> getCachedFile(String bookId) async {
    if (kIsWeb) return null;
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/epubs/$bookId.epub');
    if (await file.exists()) return file;
    return null;
  }

  /// Downloads the EPUB to local storage. Calls [onProgress] with download progress.
  /// Returns the local file on success.
  static Future<File> downloadEpub({
    required String bookId,
    required String url,
    void Function(EpubDownloadProgress)? onProgress,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final epubDir = Directory('${dir.path}/epubs');
    if (!await epubDir.exists()) await epubDir.create(recursive: true);

    final file = File('${epubDir.path}/$bookId.epub');

    final request = http.Request('GET', Uri.parse(url));
    final response = await request.send();

    if (response.statusCode != 200) {
      throw Exception('Failed to download EPUB: HTTP ${response.statusCode}');
    }

    final total = response.contentLength ?? 0;
    int received = 0;

    final sink = file.openWrite();
    try {
      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(EpubDownloadProgress(received, total));
      }
    } finally {
      await sink.close();
    }

    // Mark as cached
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefKeyPrefix$bookId', file.path);

    return file;
  }

  /// Parse an EPUB file bytes and extract passages (all paragraph text from all chapters).
  static Future<List<String>> parsePassages(Uint8List bytes) async {
    return compute(_parseEpubIsolate, bytes);
  }

  static Future<List<String>> parsePassagesFromFile(File file) async {
    final bytes = await file.readAsBytes();
    return compute(_parseEpubIsolate, bytes);
  }

  static Future<bool> isDownloaded(String bookId) async {
    final file = await getCachedFile(bookId);
    return file != null;
  }

  static Future<void> deleteCache(String bookId) async {
    final file = await getCachedFile(bookId);
    if (file != null && await file.exists()) {
      await file.delete();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefKeyPrefix$bookId');
  }

  /// Gets the local file size in MB, returns 0 if not cached.
  static Future<double> getCachedSizeMB(String bookId) async {
    final file = await getCachedFile(bookId);
    if (file == null) return 0;
    final stat = await file.stat();
    return stat.size / (1024 * 1024);
  }
}

/// Runs in an isolate — no Flutter UI calls allowed here.
Future<List<String>> _parseEpubIsolate(Uint8List bytes) async {
  try {
    final book = await EpubReader.readBook(bytes);
    final passages = <String>[];

    final chapters = book.Chapters ?? [];
    for (final chapter in chapters) {
      _extractFromChapter(chapter, passages);
    }

    // If nothing extracted from chapters, try reading content directly
    if (passages.isEmpty) {
      final content = book.Content;
      if (content != null) {
        final htmlFiles = content.Html?.values.toList() ?? [];
        for (final htmlFile in htmlFiles) {
          final extracted = _extractTextFromHtml(htmlFile.Content ?? '');
          passages.addAll(extracted);
        }
      }
    }

    return passages.where((p) => p.trim().length > 20).toList();
  } catch (e) {
    return ['Error parsing EPUB: $e'];
  }
}

void _extractFromChapter(EpubChapter chapter, List<String> out) {
  final htmlContent = chapter.HtmlContent ?? '';
  if (htmlContent.isNotEmpty) {
    out.addAll(_extractTextFromHtml(htmlContent));
  }
  for (final sub in chapter.SubChapters ?? []) {
    _extractFromChapter(sub, out);
  }
}

List<String> _extractTextFromHtml(String html) {
  final passages = <String>[];

  // Strip script and style blocks
  String cleaned = html
      .replaceAll(RegExp(r'<script[^>]*>.*?</script>', dotAll: true, caseSensitive: false), '')
      .replaceAll(RegExp(r'<style[^>]*>.*?</style>', dotAll: true, caseSensitive: false), '');

  // Convert block tags to newline separators
  cleaned = cleaned
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?p[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?div[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?h[1-6][^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</?li[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '') // strip remaining tags
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&mdash;', '—')
      .replaceAll('&ndash;', '–')
      .replaceAll('&ldquo;', '"')
      .replaceAll('&rdquo;', '"')
      .replaceAll('&lsquo;', '\u2018')
      .replaceAll('&rsquo;', '\u2019')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'");

  // Split by lines and collect non-trivial ones
  final lines = cleaned
      .split(RegExp(r'\n+'))
      .map((l) => l.trim())
      .where((l) => l.length > 20)
      .toList();

  passages.addAll(lines);
  return passages;
}
