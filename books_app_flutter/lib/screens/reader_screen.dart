import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/book.dart';
import '../models/highlight.dart';
import '../repositories/repository_locator.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

class ReaderScreen extends StatefulWidget {
  final Book book;

  const ReaderScreen({super.key, required this.book});

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  int _currentIndex = 0;
  bool _isPlaying = false;
  Timer? _autoScrollTimer;
  double _fontSize = 20.0;
  int _paceModeIndex = 0;
  final List<String> _paceLabels = ['1.0x Sync', '1.25x', 'Silent Read'];

  @override
  void initState() {
    super.initState();
    _loadSavedPosition();
  }

  Future<void> _loadSavedPosition() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt('active_passage_${widget.book.id}') ?? 0;
    if (mounted) {
      setState(() {
        if (widget.book.passages.isNotEmpty) {
          _currentIndex = savedIndex.clamp(0, widget.book.passages.length - 1);
        } else {
          _currentIndex = 0;
        }
      });
      _scrollToActive();
    }
  }

  Future<void> _savePosition(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('active_passage_${widget.book.id}', index);

    final estimatedPage = (widget.book.totalPages > 0 && widget.book.passages.isNotEmpty)
        ? ((index + 1) / widget.book.passages.length * widget.book.totalPages).round()
        : index + 1;

    await RepositoryLocator.reading.updateProgress(
      bookId: widget.book.id,
      currentPage: estimatedPage,
      totalPages: widget.book.totalPages,
      currentChapter: widget.book.currentChapter,
    );
  }

  Future<void> _saveQuote(String text) async {
    final highlight = Highlight(
      id: 'hl_${DateTime.now().millisecondsSinceEpoch}',
      userId: SupabaseService.currentUser?.id ?? 'guest_user',
      bookId: widget.book.id,
      bookTitle: widget.book.title,
      author: widget.book.author,
      selectedText: text,
      pageNumber: widget.book.currentPage,
      createdAt: DateTime.now(),
    );

    await RepositoryLocator.highlights.saveHighlight(highlight);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quote saved to Marginalia & Notes'),
          backgroundColor: FolioTheme.primaryContainer,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
    });

    if (_isPlaying) {
      _startAutoPlay();
    } else {
      _autoScrollTimer?.cancel();
    }
  }

  void _startAutoPlay() {
    _autoScrollTimer?.cancel();
    final durationSeconds = _paceModeIndex == 1 ? 4 : 6;
    _autoScrollTimer = Timer.periodic(Duration(seconds: durationSeconds), (timer) {
      if (!mounted) return;
      if (_currentIndex < widget.book.passages.length - 1) {
        _setActivePassage(_currentIndex + 1);
      } else {
        _togglePlay();
      }
    });
  }

  void _setActivePassage(int index) {
    if (index < 0 || index >= widget.book.passages.length) return;
    setState(() {
      _currentIndex = index;
    });
    _savePosition(index);
    _scrollToActive();
  }

  void _scrollToActive() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final targetOffset = (_currentIndex * 130.0).clamp(
          0.0,
          _scrollController.position.maxScrollExtent,
        );
        _scrollController.animateTo(
          targetOffset,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final passages = widget.book.passages;
    final progressValue = passages.isNotEmpty
        ? ((_currentIndex + 1) / passages.length).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: FolioTheme.readerBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header Bar
            _buildHeader(context),

            // Reading Progress Line
            LinearProgressIndicator(
              value: progressValue,
              minHeight: 2.5,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(FolioTheme.secondaryContainer),
            ),

            // Spotify Lyrics Stream or Empty State
            Expanded(
              child: passages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.menu_book, size: 48, color: Colors.white.withValues(alpha: 0.3)),
                            const SizedBox(height: 16),
                            const Text(
                              'Transcribing Passages',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Staff has uploaded this title. Full passage sync is in progress.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
                      itemCount: passages.length,
                      itemBuilder: (context, index) {
                        final isActive = index == _currentIndex;
                        return _buildPassageTile(passages[index], index, isActive);
                      },
                    ),
            ),

            // Player Deck Controls
            if (passages.isNotEmpty) _buildPlayerDeck(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  widget.book.title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.book.currentChapter,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.format_size, color: Colors.white, size: 22),
                onPressed: () {
                  setState(() {
                    _fontSize = _fontSize == 20.0
                        ? 24.0
                        : _fontSize == 24.0
                            ? 18.0
                            : 20.0;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white, size: 22),
                onPressed: widget.book.passages.isNotEmpty
                    ? () => _saveQuote(widget.book.passages[_currentIndex])
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassageTile(String text, int index, bool isActive) {
    return GestureDetector(
      onTap: () => _setActivePassage(index),
      onLongPress: () => _saveQuote(text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 32),
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: FolioTheme.secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'CURRENT FLOW',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                        color: FolioTheme.secondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: isActive ? 1.0 : 0.35,
              child: Text(
                text,
                style: TextStyle(
                  fontSize: isActive ? _fontSize * 1.05 : _fontSize,
                  height: 1.6,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive ? const Color(0xFFFBF9F5) : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayerDeck() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Telemetry
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Passage ${_currentIndex + 1} of ${widget.book.passages.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              Text(
                'p. ${widget.book.currentPage} of ${widget.book.totalPages}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Pacing & Transport Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Pace toggle button
              InkWell(
                onTap: () {
                  setState(() {
                    _paceModeIndex = (_paceModeIndex + 1) % _paceLabels.length;
                  });
                  if (_isPlaying) _startAutoPlay();
                },
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.speed, size: 14, color: FolioTheme.secondaryContainer),
                      const SizedBox(width: 4),
                      Text(
                        _paceLabels[_paceModeIndex],
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Playback Transport Buttons
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.skip_previous, color: Colors.white, size: 28),
                    onPressed: () => _setActivePassage(_currentIndex - 1),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _isPlaying ? Icons.pause : Icons.play_arrow,
                        color: FolioTheme.primary,
                        size: 30,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.skip_next, color: Colors.white, size: 28),
                    onPressed: () => _setActivePassage(_currentIndex + 1),
                  ),
                ],
              ),

              // Share / Save Quote
              IconButton(
                icon: const Icon(Icons.ios_share, color: Colors.white, size: 20),
                onPressed: widget.book.passages.isNotEmpty
                    ? () => _saveQuote(widget.book.passages[_currentIndex])
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
