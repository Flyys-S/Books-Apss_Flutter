import 'dart:async';
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repositories/repository_locator.dart';
import '../theme/app_theme.dart';
import 'book_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Function(Book) onBookSelected;

  const ExploreScreen({super.key, required this.onBookSelected});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedGenre = 'All';
  final TextEditingController _searchController = TextEditingController();
  List<Book> _books = [];
  bool _isLoading = true;
  Timer? _debounce;

  final List<String> _genres = [
    'All',
    'Literary Fiction',
    'Speculative',
    'Essays',
    'Memoir',
    'Philosophy',
  ];

  @override
  void initState() {
    super.initState();
    _performSearch();
  }

  Future<void> _performSearch() async {
    setState(() => _isLoading = true);
    try {
      final results = await RepositoryLocator.books.searchBooks(
        query: _searchController.text,
        genre: _selectedGenre,
      );
      if (mounted) {
        setState(() {
          _books = results;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _performSearch);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FolioTheme.surface,
      appBar: AppBar(
        title: const Text(
          'Search & Explore',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                filled: true,
                fillColor: FolioTheme.surfaceContainer,
                hintText: 'Search title, author, or genre...',
                hintStyle: const TextStyle(fontSize: 13, color: FolioTheme.onSurfaceVariant),
                prefixIcon: const Icon(Icons.search, size: 20, color: FolioTheme.onSurfaceVariant),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: FolioTheme.borderLinen),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: FolioTheme.borderLinen),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: FolioTheme.primary, width: 1.5),
                ),
              ),
            ),
          ),

          // Genre Pill Chips
          SizedBox(
            height: 38,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = _genres[index];
                final isSelected = genre == _selectedGenre;
                return ChoiceChip(
                  label: Text(genre),
                  selected: isSelected,
                  selectedColor: FolioTheme.primary,
                  backgroundColor: FolioTheme.surfaceContainer,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? Colors.white : FolioTheme.onSurfaceVariant,
                  ),
                  side: BorderSide(
                    color: isSelected ? FolioTheme.primary : FolioTheme.borderLinen,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  onSelected: (val) {
                    setState(() {
                      _selectedGenre = genre;
                    });
                    _performSearch();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Books List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                : _books.isEmpty
                    ? const Center(
                        child: Text(
                          'No titles found',
                          style: TextStyle(color: FolioTheme.onSurfaceVariant),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 90),
                        itemCount: _books.length,
                        separatorBuilder: (context, index) => const Divider(
                          color: FolioTheme.borderLinen,
                          height: 20,
                        ),
                        itemBuilder: (context, index) {
                          final book = _books[index];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                width: 48,
                                height: 68,
                                color: FolioTheme.primaryContainer,
                                child: Image.network(
                                  book.coverUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.book, color: Colors.white),
                                ),
                              ),
                            ),
                            title: Text(
                              book.title,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: FolioTheme.onSurface,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 2),
                                Text(
                                  book.author,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: FolioTheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 14, color: FolioTheme.secondary),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${book.rating} • ${book.genre}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: FolioTheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            trailing: const Icon(
                              Icons.arrow_forward_ios,
                              size: 14,
                              color: FolioTheme.onSurfaceVariant,
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BookDetailScreen(book: book),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
