class Highlight {
  final String id;
  final String userId;
  final String bookId;
  final String bookTitle;
  final String author;
  final String? cfiRange;
  final String selectedText;
  final String? note;
  final String colorHex;
  final int pageNumber;
  final DateTime createdAt;

  const Highlight({
    required this.id,
    required this.userId,
    required this.bookId,
    required this.bookTitle,
    required this.author,
    this.cfiRange,
    required this.selectedText,
    this.note,
    this.colorHex = '#E2C799',
    required this.pageNumber,
    required this.createdAt,
  });

  factory Highlight.fromJson(Map<String, dynamic> json) {
    return Highlight(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      bookId: json['book_id'] as String? ?? '',
      bookTitle: json['book_title'] as String? ?? json['book'] as String? ?? '',
      author: json['author'] as String? ?? '',
      cfiRange: json['cfi_range'] as String?,
      selectedText: json['selected_text'] as String? ?? json['text'] as String? ?? '',
      note: json['note'] as String?,
      colorHex: json['color_hex'] as String? ?? '#E2C799',
      pageNumber: (json['page_number'] as num?)?.toInt() ??
          (json['page'] as num?)?.toInt() ??
          1,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : (json['date'] != null
              ? DateTime.tryParse(json['date'] as String) ?? DateTime.now()
              : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'user_id': userId,
      'book_id': bookId,
      'book_title': bookTitle,
      'author': author,
      'cfi_range': cfiRange,
      'selected_text': selectedText,
      'note': note,
      'color_hex': colorHex,
      'page_number': pageNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

