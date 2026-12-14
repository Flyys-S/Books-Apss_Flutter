import 'book_repository.dart';
import 'reading_repository.dart';
import 'highlight_repository.dart';
import 'profile_repository.dart';

class RepositoryLocator {
  /// Toggle to [true] when Supabase database tables are populated with data.
  static bool useSupabase = true;

  // Cached singleton instances – avoids creating a new object on every access.
  static BookRepository? _books;
  static ReadingRepository? _reading;
  static HighlightRepository? _highlights;
  static ProfileRepository? _profile;

  static BookRepository get books =>
      _books ??= useSupabase ? SupabaseBookRepository() : MockBookRepository();

  static ReadingRepository get reading =>
      _reading ??= useSupabase ? SupabaseReadingRepository() : MockReadingRepository();

  static HighlightRepository get highlights =>
      _highlights ??= useSupabase ? SupabaseHighlightRepository() : MockHighlightRepository();

  static ProfileRepository get profile =>
      _profile ??= useSupabase ? SupabaseProfileRepository() : MockProfileRepository();

  /// Call when switching between Supabase and Mock to reset cached instances.
  static void reset() {
    _books = null;
    _reading = null;
    _highlights = null;
    _profile = null;
  }
}

