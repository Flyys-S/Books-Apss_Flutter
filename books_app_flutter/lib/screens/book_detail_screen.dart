import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repositories/repository_locator.dart';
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

  @override
  void initState() {
    super.initState();
    _checkStatus();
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
            // Center Cover Art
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
                      // Tactile spine crease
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

            // Metadata Row (Rating, Pages, Genre)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMetaPill(Icons.star, '${book.rating}', 'Rating'),
                _buildMetaPill(Icons.menu_book, '${book.totalPages}', 'Pages'),
                _buildMetaPill(Icons.category_outlined, book.genre, 'Genre'),
              ],
            ),
            const SizedBox(height: 24),

            // Start/Continue Reading CTA Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: FolioTheme.primary,
                  foregroundColor: FolioTheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  _readingStatus == 'reading'
                      ? 'Continue Reading (Lyrics Mode)'
                      : 'Start Reading (Lyrics Mode)',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                onPressed: () async {
                  await RepositoryLocator.reading.setReadingStatus(
                    bookId: book.id,
                    status: 'reading',
                  );
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReaderScreen(book: book),
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 28),

            // Synopsis / Description Block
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

            // Table of Contents Preview
            const Text(
              'Passages Preview',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: FolioTheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: book.passages.length.clamp(0, 3),
              separatorBuilder: (context, index) => const Divider(
                color: FolioTheme.borderLinen,
                height: 16,
              ),
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    radius: 12,
                    backgroundColor: FolioTheme.surfaceContainer,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: FolioTheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    book.passages[index],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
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
