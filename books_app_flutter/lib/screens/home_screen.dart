import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/highlight.dart';
import '../models/user_profile.dart';
import '../repositories/repository_locator.dart';
import '../theme/app_theme.dart';
import 'book_detail_screen.dart';
import 'reader_screen.dart';

class HomeScreen extends StatefulWidget {
  final Book currentBook;
  final Function(Book) onBookSelected;

  const HomeScreen({
    super.key,
    required this.currentBook,
    required this.onBookSelected,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Book> _curatedBooks = [];
  Highlight? _recentSnippet;
  UserProfile? _profile;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final booksFuture = RepositoryLocator.books.getCuratedBooks();
      final highlightsFuture = RepositoryLocator.highlights.getHighlights();
      final profileFuture = RepositoryLocator.profile.getProfile();

      final results = await Future.wait([booksFuture, highlightsFuture, profileFuture]);

      if (mounted) {
        setState(() {
          _curatedBooks = results[0] as List<Book>;
          final highlights = results[1] as List<Highlight>;
          _recentSnippet = highlights.isNotEmpty ? highlights.first : null;
          _profile = results[2] as UserProfile?;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _curatedBooks = MockBooks.curatedList;
          _isLoading = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = _profile?.displayName ?? 'Hugo';
    final streak = _profile?.currentStreak ?? 14;

    return Scaffold(
      backgroundColor: FolioTheme.surface,
      appBar: AppBar(
        title: const Text(
          'Home',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: FolioTheme.onSurfaceVariant),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: FolioTheme.primary,
              child: Text(
                displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Editorial Greeting Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good evening, $displayName',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: FolioTheme.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: FolioTheme.secondaryContainer,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Quiet hours • 32m read today',
                            style: TextStyle(
                              fontSize: 13,
                              color: FolioTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: FolioTheme.surfaceContainer,
                      shape: BoxShape.circle,
                      border: Border.all(color: FolioTheme.borderLinen),
                    ),
                    child: const Icon(Icons.timer_outlined, size: 20, color: FolioTheme.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Currently Reading Spotlight Bento Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: FolioTheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: FolioTheme.borderLinen),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Spine book cover
                        GestureDetector(
                          onTap: () => widget.onBookSelected(widget.currentBook),
                          child: Container(
                            width: 80,
                            height: 120,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Image.network(
                                      widget.currentBook.coverUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          Container(color: FolioTheme.primaryContainer),
                                    ),
                                  ),
                                  Positioned(
                                    left: 0,
                                    top: 0,
                                    bottom: 0,
                                    width: 4,
                                    child: Container(color: Colors.black.withValues(alpha: 0.2)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Metadata
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.bookmark, size: 14, color: FolioTheme.secondary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'IN PROGRESS',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.bold,
                                      color: FolioTheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.currentBook.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: FolioTheme.onSurface,
                                ),
                              ),
                              Text(
                                widget.currentBook.author,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: FolioTheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${(widget.currentBook.progress * 100).toInt()}% completed',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: FolioTheme.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    'p. ${widget.currentBook.currentPage} of ${widget.currentBook.totalPages}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: FolioTheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                value: widget.currentBook.progress,
                                minHeight: 4,
                                backgroundColor: FolioTheme.surfaceContainerHighest,
                                valueColor:
                                    const AlwaysStoppedAnimation<Color>(FolioTheme.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Action Button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: FolioTheme.primaryContainer,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow, size: 20),
                        label: const Text(
                          'Continue Session (Lyrics Mode)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ReaderScreen(book: widget.currentBook),
                            ),
                          ).then((_) => _loadData());
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Notion-Style Cadence & Micro-Habit Stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: FolioTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: FolioTheme.borderLinen),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'RHYTHM',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: FolioTheme.secondary,
                                ),
                              ),
                              Icon(Icons.eco, size: 16, color: FolioTheme.secondary),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                '$streak',
                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'days streak',
                                style: TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: FolioTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: FolioTheme.borderLinen),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                '2024 SHELF',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: FolioTheme.primary,
                                ),
                              ),
                              Icon(Icons.flag, size: 16, color: FolioTheme.primary),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: const [
                              Text(
                                '24',
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '/ 35 books',
                                style: TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Curated Shelves & Recommendations Carousel
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Morning Essays & Non-Fiction',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: FolioTheme.primary,
                    ),
                  ),
                  Text(
                    'Curated',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: FolioTheme.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      scrollDirection: Axis.horizontal,
                      itemCount: _curatedBooks.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final book = _curatedBooks[index];
                        return _buildBookCard(context, book);
                      },
                    ),
            ),
            const SizedBox(height: 20),

            // 5. Recently Logged Marginalia & Aesthetic Quote Tile
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Row(
                        children: [
                          Icon(Icons.format_quote, size: 18, color: FolioTheme.primary),
                          SizedBox(width: 4),
                          Text(
                            'Marginalia Snippet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: FolioTheme.primary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Recent highlight',
                        style: TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: FolioTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: FolioTheme.borderLinen),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _recentSnippet != null
                              ? '“${_recentSnippet!.selectedText}”'
                              : '“It was one of those midsummer Sundays when everyone sits in the garden, and you feel that nothing could ever hurt you in this light.”',
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            fontStyle: FontStyle.italic,
                            color: FolioTheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _recentSnippet != null
                              ? '${_recentSnippet!.author} • Page ${_recentSnippet!.pageNumber}'
                              : 'Kazuo Ishiguro • Page 142',
                          style: const TextStyle(fontSize: 12, color: FolioTheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(BuildContext context, Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => BookDetailScreen(book: book)),
        ).then((_) => _loadData());
      },
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                  width: 120,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(color: FolioTheme.primaryContainer),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: FolioTheme.onSurface,
              ),
            ),
            Text(
              book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
