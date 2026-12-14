import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repositories/repository_locator.dart';
import '../services/epub_service.dart';
import '../theme/app_theme.dart';
import 'reader_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  bool _isSaved = false;
  String _readingStatus = 'none';

  // Download / EPUB state
  _EpubState _epubState = _EpubState.checking;
  double _downloadProgress = 0.0;
  String? _epubError;
  List<String>? _parsedPassages;

  @override
  void initState() {
    super.initState();
    _checkStatus();
    _checkEpubCache();
  }

  Future<void> _checkStatus() async {
    final library = await RepositoryLocator.reading.getUserLibrary();
    final match = library.where((p) => p.bookId == widget.book.id).toList();
    if (match.isNotEmpty && mounted) {
      setState(() {
        _isSaved = true;
        _readingStatus = match.first.status;
      });
    }
  }

  Future<void> _checkEpubCache() async {
    final epubUrl = widget.book.epubUrl;

    // Web: no file system caching, use description passages
    if (kIsWeb || epubUrl == null || epubUrl.isEmpty) {
      setState(() => _epubState = _EpubState.noEpub);
      return;
    }

    final cached = await EpubService.getCachedFile(widget.book.id);
    if (cached != null) {
      setState(() => _epubState = _EpubState.parsing);
      await _parseFile(cached);
    } else {
      setState(() => _epubState = _EpubState.notDownloaded);
    }
  }

  Future<void> _startDownload() async {
    final epubUrl = widget.book.epubUrl;
    if (epubUrl == null || epubUrl.isEmpty) return;

    setState(() {
      _epubState = _EpubState.downloading;
      _downloadProgress = 0.0;
      _epubError = null;
    });

    try {
      final file = await EpubService.downloadEpub(
        bookId: widget.book.id,
        url: epubUrl,
        onProgress: (p) {
          if (mounted) {
            setState(() => _downloadProgress = p.fraction);
          }
        },
      );
      if (!mounted) return;
      setState(() => _epubState = _EpubState.parsing);
      await _parseFile(file);
    } catch (e) {
      if (mounted) {
        setState(() {
          _epubState = _EpubState.error;
          _epubError = e.toString();
        });
      }
    }
  }

  Future<void> _parseFile(File file) async {
    try {
      final passages = await EpubService.parsePassagesFromFile(file);
      if (mounted) {
        setState(() {
          _parsedPassages = passages;
          _epubState = _EpubState.ready;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _epubState = _EpubState.error;
          _epubError = 'Parse error: $e';
        });
      }
    }
  }

  Future<void> _toggleBookmark() async {
    final newStatus = _isSaved ? 'none' : 'want_to_read';
    setState(() => _isSaved = !_isSaved);
    await RepositoryLocator.reading.setReadingStatus(
      bookId: widget.book.id,
      status: newStatus,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isSaved ? 'Added to your shelf' : 'Removed from shelf'),
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _openReader() async {
    final passages = _parsedPassages ?? widget.book.passages;
    final bookWithPassages = widget.book.copyWith(passages: passages);

    await RepositoryLocator.reading.setReadingStatus(
      bookId: widget.book.id,
      status: 'reading',
    );

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReaderScreen(book: bookWithPassages),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    return Scaffold(
      backgroundColor: FolioTheme.surface,
      appBar: AppBar(
        title: Text(book.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(_isSaved ? Icons.bookmark : Icons.bookmark_border),
            color: _isSaved ? FolioTheme.secondary : null,
            onPressed: _toggleBookmark,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Art
            Center(
              child: Container(
                width: 170,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.network(
                          book.coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: FolioTheme.primaryContainer),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 6,
                        child: Container(
                          color: Colors.black.withValues(alpha: 0.18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Title & Author
            Center(
              child: Column(
                children: [
                  Text(
                    book.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: FolioTheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.author,
                    style: const TextStyle(
                      fontSize: 15,
                      color: FolioTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Metadata Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetaPill(Icons.star, '${book.rating}', 'Rating'),
                _buildMetaPill(Icons.menu_book, '${book.totalPages}', 'Pages'),
                _buildMetaPill(Icons.category_outlined, book.genre, 'Genre'),
              ],
            ),
            const SizedBox(height: 24),

            // EPUB Download / Read CTA
            _buildEpubCta(book),
            const SizedBox(height: 28),

            // Synopsis
            const Text(
              'Synopsis',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: FolioTheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              book.description,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: FolioTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 28),

            // Passages count chip
            if (_epubState == _EpubState.ready && _parsedPassages != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: FolioTheme.primaryContainer.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: FolioTheme.primaryContainer.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.article_outlined, size: 16, color: FolioTheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${_parsedPassages!.length} passages extracted from EPUB',
                      style: const TextStyle(
                        fontSize: 13,
                        color: FolioTheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildEpubCta(Book book) {
    switch (_epubState) {
      case _EpubState.checking:
        return _buildCtaShell(
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 10),
              Text('Checking local cache…', style: TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
          onTap: null,
          color: FolioTheme.primary.withValues(alpha: 0.6),
        );

      case _EpubState.notDownloaded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCtaShell(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.download_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Download & Read  (${_fileSizeMb(book)})',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              onTap: _startDownload,
              color: FolioTheme.primary,
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Downloads once · reads offline forever',
                style: TextStyle(
                    fontSize: 12, color: FolioTheme.onSurfaceVariant.withValues(alpha: 0.7)),
              ),
            ),
          ],
        );

      case _EpubState.downloading:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCtaShell(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Downloading… ${(_downloadProgress * 100).toInt()}%',
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
              onTap: null,
              color: FolioTheme.primary.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _downloadProgress,
                minHeight: 4,
                backgroundColor: FolioTheme.surfaceContainerHighest,
                valueColor: const AlwaysStoppedAnimation<Color>(FolioTheme.secondary),
              ),
            ),
          ],
        );

      case _EpubState.parsing:
        return _buildCtaShell(
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              ),
              SizedBox(width: 10),
              Text('Extracting passages…', style: TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
          onTap: null,
          color: FolioTheme.primary.withValues(alpha: 0.7),
        );

      case _EpubState.ready:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCtaShell(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    _readingStatus == 'reading'
                        ? 'Continue Reading (Lyrics Mode)'
                        : 'Start Reading (Lyrics Mode)',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              onTap: _openReader,
              color: FolioTheme.primary,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.delete_outline, size: 14),
                label: const Text('Remove download'),
                style: TextButton.styleFrom(
                  foregroundColor: FolioTheme.onSurfaceVariant,
                  textStyle: const TextStyle(fontSize: 12),
                ),
                onPressed: () async {
                  await EpubService.deleteCache(widget.book.id);
                  if (mounted) {
                    setState(() {
                      _epubState = _EpubState.notDownloaded;
                      _parsedPassages = null;
                    });
                  }
                },
              ),
            ),
          ],
        );

      case _EpubState.noEpub:
        return _buildCtaShell(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.play_arrow, color: Colors.white, size: 22),
              const SizedBox(width: 8),
              Text(
                _readingStatus == 'reading'
                    ? 'Continue Reading (Preview Mode)'
                    : 'Start Reading (Preview Mode)',
                style: const TextStyle(
                    color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          onTap: _openReader,
          color: FolioTheme.primary,
        );

      case _EpubState.error:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildCtaShell(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.refresh, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Text('Retry Download',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                ],
              ),
              onTap: _startDownload,
              color: Colors.red.shade700,
            ),
            if (_epubError != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _epubError!,
                  style: TextStyle(fontSize: 11, color: Colors.red.shade400),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        );
    }
  }

  Widget _buildCtaShell({
    required Widget child,
    required VoidCallback? onTap,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: child,
      ),
    );
  }

  String _fileSizeMb(Book book) {
    // Rough estimate: average EPUB is ~1 byte per word; 250 words/page
    final estimatedMb = (book.totalPages * 250 * 6) / (1024 * 1024);
    if (estimatedMb < 1.0) return '< 1 MB';
    return '~${estimatedMb.toStringAsFixed(1)} MB';
  }

  Widget _buildMetaPill(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: FolioTheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: FolioTheme.borderLinen),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: FolioTheme.secondary),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: FolioTheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

enum _EpubState { checking, notDownloaded, downloading, parsing, ready, noEpub, error }
