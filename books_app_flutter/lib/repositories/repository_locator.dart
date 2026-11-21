import 'book_repository.dart';
import 'reading_repository.dart';
import 'highlight_repository.dart';
import 'profile_repository.dart';

class RepositoryLocator {
  /// Toggle to [true] when Supabase database tables are populated with data.
  /// Currently set to [false] so the user pages run seamlessly on mock/local data.
  static bool useSupabase = false;

  static BookRepository get books =>
      useSupabase ? SupabaseBookRepository() : MockBookRepository();

  static ReadingRepository get reading =>
      useSupabase ? SupabaseReadingRepository() : MockReadingRepository();

  static HighlightRepository get highlights =>
      useSupabase ? SupabaseHighlightRepository() : MockHighlightRepository();

  static ProfileRepository get profile =>
      useSupabase ? SupabaseProfileRepository() : MockProfileRepository();
}

