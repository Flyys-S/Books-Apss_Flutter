class ReadingProgress {
  final String id;
  final String userId;
  final String bookId;
  final String status; // 'want_to_read', 'reading', 'finished'
  final String? currentCfi;
  final String currentChapter;
  final int currentPage;
  final double progressPercent;
  final DateTime lastReadAt;

  const ReadingProgress({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.status,
    this.currentCfi,
    required this.currentChapter,
    required this.currentPage,
    required this.progressPercent,
    required this.lastReadAt,
  });

  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    return ReadingProgress(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      bookId: json['book_id'] as String? ?? '',
      status: json['status'] as String? ?? 'reading',
      currentCfi: json['current_cfi'] as String?,
      currentChapter: json['current_chapter'] as String? ?? 'Chapter 1',
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      progressPercent: (json['progress_percent'] as num?)?.toDouble() ?? 0.0,
      lastReadAt: json['last_read_at'] != null
          ? DateTime.tryParse(json['last_read_at'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'book_id': bookId,
      'status': status,
      'current_cfi': currentCfi,
      'current_chapter': currentChapter,
      'current_page': currentPage,
      'progress_percent': progressPercent,
      'last_read_at': lastReadAt.toIso8601String(),
    };
  }

  ReadingProgress copyWith({
    String? status,
    String? currentCfi,
    String? currentChapter,
    int? currentPage,
    double? progressPercent,
    DateTime? lastReadAt,
  }) {
    return ReadingProgress(
      id: id,
      userId: userId,
      bookId: bookId,
      status: status ?? this.status,
      currentCfi: currentCfi ?? this.currentCfi,
      currentChapter: currentChapter ?? this.currentChapter,
      currentPage: currentPage ?? this.currentPage,
      progressPercent: progressPercent ?? this.progressPercent,
      lastReadAt: lastReadAt ?? this.lastReadAt,
    );
  }
}

