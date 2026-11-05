import 'package:flutter/material.dart';
import '../models/book.dart';
import '../theme/app_theme.dart';

class MiniPlayerBar extends StatelessWidget {
  final Book book;
  final bool isPlaying;
  final VoidCallback onTogglePlay;
  final VoidCallback onTap;

  const MiniPlayerBar({
    super.key,
    required this.book,
    required this.isPlaying,
    required this.onTogglePlay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: FolioTheme.surfaceElevated.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: FolioTheme.borderLinen),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top progress bar line
              LinearProgressIndicator(
                value: book.progress,
                minHeight: 3,
                backgroundColor: FolioTheme.surfaceContainerHighest,
                valueColor: const AlwaysStoppedAnimation<Color>(FolioTheme.primary),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    // Book artwork
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 40,
                        height: 40,
                        color: FolioTheme.primaryContainer,
                        child: Image.network(
                          book.coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.book, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title & Chapter
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            book.currentChapter,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: FolioTheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            book.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: FolioTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Play/Pause Action
                    IconButton(
                      icon: Icon(
                        isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill,
                        color: FolioTheme.primary,
                        size: 34,
                      ),
                      onPressed: onTogglePlay,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
