import '../models/book.dart';
import '../services/supabase_service.dart';

abstract class BookRepository {
  Future<List<Book>> getCuratedBooks();
  Future<List<Book>> searchBooks({String? query, String? genre});
  Future<Book?> getBookById(String id);
}

class MockBookRepository implements BookRepository {
  @override
  Future<List<Book>> getCuratedBooks() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return MockBooks.curatedList;
  }

  @override
  Future<List<Book>> searchBooks({String? query, String? genre}) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final all = [MockBooks.primaryBook, ...MockBooks.curatedList];
    return all.where((b) {
      final matchesGenre = genre == null || genre == 'All' || b.genre.toLowerCase() == genre.toLowerCase();
      final q = (query ?? '').trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q);
      return matchesGenre && matchesQuery;
    }).toList();
  }

  @override
  Future<Book?> getBookById(String id) async {
    final all = [MockBooks.primaryBook, ...MockBooks.curatedList];
    try {
      return all.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}

class SupabaseBookRepository implements BookRepository {
  @override
  Future<List<Book>> getCuratedBooks() async {
    final res = await SupabaseService.client
        .from('books')
        .select()
        .order('created_at', ascending: false)
        .limit(10);
    return (res as List).map((row) => Book.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<Book>> searchBooks({String? query, String? genre}) async {
    var builder = SupabaseService.client.from('books').select();

    if (genre != null && genre.isNotEmpty && genre != 'All') {
      builder = builder.contains('genres', [genre]);
    }

    if (query != null && query.trim().isNotEmpty) {
      builder = builder.ilike('title', '%${query.trim()}%');
    }

    final res = await builder;
    return (res as List).map((row) => Book.fromJson(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<Book?> getBookById(String id) async {
    final res = await SupabaseService.client
        .from('books')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (res == null) return null;
    return Book.fromJson(res);
  }
}

