import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/highlight.dart';
import '../services/supabase_service.dart';

abstract class HighlightRepository {
  Future<List<Highlight>> getHighlights({String? bookId});
  Future<void> saveHighlight(Highlight highlight);
  Future<void> deleteHighlight(String id);
}

class MockHighlightRepository implements HighlightRepository {
  static const String _storageKey = 'saved_quotes';

  @override
  Future<List<Highlight>> getHighlights({String? bookId}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    final list = raw.map((str) {
      final map = jsonDecode(str) as Map<String, dynamic>;
      return Highlight.fromJson(map);
    }).toList();

    if (bookId != null && bookId.isNotEmpty) {
      return list.where((h) => h.bookId == bookId).toList();
    }
    return list.reversed.toList();
  }

  @override
  Future<void> saveHighlight(Highlight highlight) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    raw.add(jsonEncode(highlight.toJson()));
    await prefs.setStringList(_storageKey, raw);
  }

  @override
  Future<void> deleteHighlight(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_storageKey) ?? [];
    final updated = raw.where((str) {
      final map = jsonDecode(str) as Map<String, dynamic>;
      final hId = map['id'] ?? map['text'];
      return hId != id;
    }).toList();
    await prefs.setStringList(_storageKey, updated);
  }
}

class SupabaseHighlightRepository implements HighlightRepository {
  @override
  Future<List<Highlight>> getHighlights({String? bookId}) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return [];

    var builder = SupabaseService.client
        .from('highlights')
        .select()
        .eq('user_id', userId);

    if (bookId != null && bookId.isNotEmpty) {
      builder = builder.eq('book_id', bookId);
    }

    final res = await builder.order('created_at', ascending: false);
    return (res as List).map((r) => Highlight.fromJson(r as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> saveHighlight(Highlight highlight) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    await SupabaseService.client.from('highlights').insert({
      'user_id': userId,
      'book_id': highlight.bookId,
      'book_title': highlight.bookTitle,
      'author': highlight.author,
      'cfi_range': highlight.cfiRange,
      'selected_text': highlight.selectedText,
      'note': highlight.note,
      'color_hex': highlight.colorHex,
      'page_number': highlight.pageNumber,
    });
  }

  @override
  Future<void> deleteHighlight(String id) async {
    await SupabaseService.client.from('highlights').delete().eq('id', id);
  }
}

