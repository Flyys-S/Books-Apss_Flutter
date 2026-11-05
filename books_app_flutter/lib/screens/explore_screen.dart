import 'package:flutter/material.dart';
import '../models/book.dart';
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

  final List<String> _genres = [
    'All',
    'Literary Fiction',
    'Speculative',
    'Essays',
    'Memoir',
    'Philosophy',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allBooks = [MockBooks.primaryBook, ...MockBooks.curatedList];
    final filtered = allBooks.where((b) {
      final matchesGenre = _selectedGenre == 'All' || b.genre == _selectedGenre;
      final matchesSearch = _searchController.text.isEmpty ||
          b.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
          b.author.toLowerCase().contains(_searchController.text.toLowerCase());
      return matchesGenre && matchesSearch;
    }).toList();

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
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                filled: true,
                fillColor: FolioTheme.surfaceContainer,
                hintText: 'Search title, author, or passage...',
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
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Books List
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No titles found',
                      style: TextStyle(color: FolioTheme.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.only(left: 20, right: 20, bottom: 90),
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const Divider(
                      color: FolioTheme.borderLinen,
                      height: 20,
                    ),
                    itemBuilder: (context, index) {
                      final book = filtered[index];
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

