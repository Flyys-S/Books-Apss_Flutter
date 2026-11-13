class Book {
  final String id;
  final String title;
  final String author;
  final String genre;
  final double rating;
  final int totalPages;
  final int currentPage;
  final String coverUrl;
  final String? epubUrl;
  final String currentChapter;
  final String description;
  final List<String> passages;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.genre,
    required this.rating,
    required this.totalPages,
    required this.currentPage,
    required this.coverUrl,
    this.epubUrl,
    required this.currentChapter,
    required this.description,
    required this.passages,
  });

  double get progress => totalPages > 0 ? (currentPage / totalPages).clamp(0.0, 1.0) : 0.0;

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      genre: (json['genres'] is List && (json['genres'] as List).isNotEmpty)
          ? (json['genres'] as List).first.toString()
          : (json['genre'] as String? ?? 'General'),
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 250,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 0,
      coverUrl: json['cover_url'] as String? ??
          'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&q=80&w=600',
      epubUrl: json['epub_url'] as String?,
      currentChapter: json['current_chapter'] as String? ?? 'Chapter 1',
      description: json['description'] as String? ?? '',
      passages: (json['passages'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'title': title,
      'author': author,
      'genre': genre,
      'rating': rating,
      'total_pages': totalPages,
      'current_page': currentPage,
      'cover_url': coverUrl,
      'epub_url': epubUrl,
      'current_chapter': currentChapter,
      'description': description,
      'passages': passages,
    };
  }

  Book copyWith({
    String? title,
    String? author,
    String? genre,
    double? rating,
    int? totalPages,
    int? currentPage,
    String? coverUrl,
    String? epubUrl,
    String? currentChapter,
    String? description,
    List<String>? passages,
  }) {
    return Book(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      genre: genre ?? this.genre,
      rating: rating ?? this.rating,
      totalPages: totalPages ?? this.totalPages,
      currentPage: currentPage ?? this.currentPage,
      coverUrl: coverUrl ?? this.coverUrl,
      epubUrl: epubUrl ?? this.epubUrl,
      currentChapter: currentChapter ?? this.currentChapter,
      description: description ?? this.description,
      passages: passages ?? this.passages,
    );
  }
}

class SavedQuote {
  final String bookTitle;
  final String author;
  final String text;
  final int pageNumber;
  final DateTime timestamp;

  const SavedQuote({
    required this.bookTitle,
    required this.author,
    required this.text,
    required this.pageNumber,
    required this.timestamp,
  });
}

class MockBooks {
  static final Book primaryBook = Book(
    id: 'remains-of-the-day',
    title: 'The Remains of the Day',
    author: 'Kazuo Ishiguro',
    genre: 'Literary Fiction',
    rating: 4.8,
    totalPages: 245,
    currentPage: 164,
    currentChapter: 'Day Two: Afternoon',
    coverUrl:
        'https://images.unsplash.com/photo-1544947950-fa07a98d237f?auto=format&fit=crop&q=80&w=600',
    description:
        'A profound and heartbreaking reflection on service, memory, missed opportunity, and unexpressed love during the twilight of British aristocracy.',
    passages: [
      'It seems increasingly likely that I really will undertake the expedition that has been preoccupying my imagination now for some days.',
      'An expedition, I should clarify, which will take me throughout the West Country by motor car, away from Darlington Hall for at least five or six days.',
      'What is the purpose of hashing over one’s errors over and over again? One does not need to delve so constantly into memories to discover that our profession demands its own brand of quiet surrender.',
      'There was, after all, little purpose in fretting about what had slipped beyond recall or what Miss Kenton might say when we finally met again in Somerset.',
      'Evening had deepened around the hedgerows, and the pale light clung only to the highest reaches of the ancient elms, casting gentle shadows across the bonnet of the motor.',
      'A dignity, I have long maintained, consists not in flamboyant gestures, but in never abandoning one’s post, come what may.',
      'In any case, there is little doubt that the evening is often the best part of the day. You have done your day’s work; now you can put your feet up and enjoy it.',
    ],
  );

  static final List<Book> curatedList = [
    Book(
      id: 'klara-and-the-sun',
      title: 'Klara and the Sun',
      author: 'Kazuo Ishiguro',
      genre: 'Speculative',
      rating: 4.8,
      totalPages: 304,
      currentPage: 90,
      currentChapter: 'Part Two',
      coverUrl:
          'https://images.unsplash.com/photo-1512820790803-83ca734da794?auto=format&fit=crop&q=80&w=600',
      description:
          'A luminous look at our rapidly-changing modern world through the eyes of an unforgettable narrator.',
      passages: [
        'The Sun was kind to us today, pouring his special nourishment straight through the glass pane.',
        'Manager believed that good posture was key for any AF hoping to be chosen by a kind customer.',
        'Sometimes people are lonely even when they sit side by side in a room together.',
      ],
    ),
    Book(
      id: 'swim-in-pond',
      title: 'A Swim in a Pond in the Rain',
      author: 'George Saunders',
      genre: 'Essays',
      rating: 4.9,
      totalPages: 416,
      currentPage: 120,
      currentChapter: 'Reading Chekhov',
      coverUrl:
          'https://images.unsplash.com/photo-1497633762265-9d179a990aa6?auto=format&fit=crop&q=80&w=600',
      description:
          'Seven essays based on a master class taught at Syracuse University examining classic 19th-century Russian short stories.',
      passages: [
        'A story is a linear journey through the mind of the reader, guided by the author.',
        'We enter a story to be changed, and we exit it carrying a kernel of genuine empathy.',
      ],
    ),
    Book(
      id: 'briefly-gorgeous',
      title: "On Earth We're Briefly Gorgeous",
      author: 'Ocean Vuong',
      genre: 'Memoir',
      rating: 4.7,
      totalPages: 256,
      currentPage: 45,
      currentChapter: 'Letter One',
      coverUrl:
          'https://images.unsplash.com/photo-1476275466078-4007374efbbe?auto=format&fit=crop&q=80&w=600',
      description:
          'A letter from a son to a mother who cannot read, unearthing a family history begun before he was born.',
      passages: [
        'Let me begin again. Dear Ma, I am writing to reach you—even if each word I put down is one word closer to where you cannot follow.',
        'They say nothing lasts, but they’re not saying it right. You have to say it in a way that sounds like forgiveness.',
      ],
    ),
  ];
}
