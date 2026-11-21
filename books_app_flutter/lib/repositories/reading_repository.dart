import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reading_progress.dart';
import '../services/supabase_service.dart';

abstract class ReadingRepository {
  Future<ReadingProgress?> getCurrentlyReading();
  Future<List<ReadingProgress>> getUserLibrary({String? status});
  Future<void> updateProgress({
    required String bookId,
    required int currentPage,
    required int totalPages,
    required String currentChapter,
    String? cfi,
  });
  Future<void> setReadingStatus({
    required String bookId,
    required String status,
  });
}

class MockReadingRepository implements ReadingRepository {
  static const String _storageKey = 'mock_user_books';

  @override
  Future<ReadingProgress?> getCurrentlyReading() async {
    final list = await getUserLibrary();
    if (list.isEmpty) {
      return ReadingProgress(
        id: 'mock-progress-1',
        userId: 'mock-user',
        bookId: 'remains-of-the-day',
        status: 'reading',
        currentChapter: 'Day Two: Afternoon',
        currentPage: 164,
        progressPercent: 0.68,
        lastReadAt: DateTime.now(),
      );
    }
    return list.firstWhere(
      (p) => p.status == 'reading',
      orElse: () => list.first,
    );
  }

  @override
  Future<List<ReadingProgress>> getUserLibrary({String? status}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    final items = raw
        .map((str) => ReadingProgress.fromJson(jsonDecode(str) as Map<String, dynamic>))
        .toList();

    if (status != null && status.isNotEmpty) {
      return items.where((i) => i.status == status).toList();
    }
    return items;
  }

  @override
  Future<void> updateProgress({
    required String bookId,
    required int currentPage,
    required int totalPages,
    required String currentChapter,
    String? cfi,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final library = await getUserLibrary();
    final percent = totalPages > 0 ? (currentPage / totalPages).clamp(0.0, 1.0) : 0.0;

    final index = library.indexWhere((p) => p.bookId == bookId);
    final updated = ReadingProgress(
      id: index >= 0 ? library[index].id : 'prog_$bookId',
      userId: SupabaseService.currentUser?.id ?? 'guest_user',
      bookId: bookId,
      status: percent >= 1.0 ? 'finished' : 'reading',
      currentCfi: cfi,
      currentChapter: currentChapter,
      currentPage: currentPage,
      progressPercent: percent,
      lastReadAt: DateTime.now(),
    );

    if (index >= 0) {
      library[index] = updated;
    } else {
      library.add(updated);
    }

    final raw = library.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_storageKey, raw);
  }

  @override
  Future<void> setReadingStatus({
    required String bookId,
    required String status,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final library = await getUserLibrary();
    final index = library.indexWhere((p) => p.bookId == bookId);

    if (index >= 0) {
      library[index] = library[index].copyWith(status: status);
    } else {
      library.add(
        ReadingProgress(
          id: 'prog_$bookId',
          userId: SupabaseService.currentUser?.id ?? 'guest_user',
          bookId: bookId,
          status: status,
          currentChapter: 'Chapter 1',
          currentPage: 1,
          progressPercent: 0.0,
          lastReadAt: DateTime.now(),
        ),
      );
    }

    final raw = library.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_storageKey, raw);
  }
}

class SupabaseReadingRepository implements ReadingRepository {
  @override
  Future<ReadingProgress?> getCurrentlyReading() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return null;

    final res = await SupabaseService.client
        .from('user_books')
        .select()
        .eq('user_id', userId)
        .eq('status', 'reading')
        .order('last_read_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (res == null) return null;
    return ReadingProgress.fromJson(res);
  }

  @override
  Future<List<ReadingProgress>> getUserLibrary({String? status}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    var builder = SupabaseService.client
        .from('user_books')
        .select()
        .eq('user_id', userId);

    if (status != null && status.isNotEmpty) {
      builder = builder.eq('status', status);
    }

    final res = await builder.order('last_read_at', ascending: false);
    return (res as List).map((r) => ReadingProgress.fromJson(r as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> updateProgress({
    required String bookId,
    required int currentPage,
    required int totalPages,
    required String currentChapter,
    String? cfi,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    final percent = totalPages > 0 ? (currentPage / totalPages).clamp(0.0, 1.0) : 0.0;
    await SupabaseService.client.from('user_books').upsert({
      'user_id': userId,
      'book_id': bookId,
      'current_page': currentPage,
      'progress_percent': percent,
      'current_chapter': currentChapter,
      'current_cfi': cfi,
      'status': percent >= 1.0 ? 'finished' : 'reading',
      'last_read_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,book_id');
  }

  @override
  Future<void> setReadingStatus({
    required String bookId,
    required String status,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    await SupabaseService.client.from('user_books').upsert({
      'user_id': userId,
      'book_id': bookId,
      'status': status,
      'last_read_at': DateTime.now().toIso8601String(),
    }, onConflict: 'user_id,book_id');
  }
}

