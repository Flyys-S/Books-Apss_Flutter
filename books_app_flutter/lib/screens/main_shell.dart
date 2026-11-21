import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repositories/repository_locator.dart';
import '../theme/app_theme.dart';
import '../widgets/mini_player_bar.dart';
import 'home_screen.dart';
import 'explore_screen.dart';
import 'profile_screen.dart';
import 'reader_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  Book _activeBook = MockBooks.primaryBook;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentlyReading();
  }

  Future<void> _loadCurrentlyReading() async {
    final progress = await RepositoryLocator.reading.getCurrentlyReading();
    if (progress != null) {
      final book = await RepositoryLocator.books.getBookById(progress.bookId);
      if (book != null && mounted) {
        setState(() {
          _activeBook = book.copyWith(
            currentPage: progress.currentPage,
            currentChapter: progress.currentChapter,
          );
        });
      }
    } else {
      final curated = await RepositoryLocator.books.getCuratedBooks();
      if (curated.isNotEmpty && mounted) {
        setState(() {
          _activeBook = curated.first;
        });
      }
    }
  }

  void _onBookSelected(Book book) {
    setState(() {
      _activeBook = book;
    });
    _openReader(book);
  }

  void _openReader(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReaderScreen(book: book),
      ),
    ).then((_) {
      _loadCurrentlyReading();
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        currentBook: _activeBook,
        onBookSelected: _onBookSelected,
      ),
      ExploreScreen(
        onBookSelected: _onBookSelected,
      ),
      const ProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: FolioTheme.surface,
      body: Stack(
        children: [
          // Current Tab Page
          screens[_currentIndex],

          // Sticky Spotify-Style Mini-Reader Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MiniPlayerBar(
              book: _activeBook,
              isPlaying: _isPlaying,
              onTogglePlay: () {
                setState(() {
                  _isPlaying = !_isPlaying;
                });
              },
              onTap: () => _openReader(_activeBook),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: FolioTheme.borderLinen, width: 0.8),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_stories_outlined),
              activeIcon: Icon(Icons.auto_stories),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              activeIcon: Icon(Icons.search, size: 26),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

