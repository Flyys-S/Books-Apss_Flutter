import '../models/user_profile.dart';
import '../services/supabase_service.dart';

abstract class ProfileRepository {
  Future<UserProfile?> getProfile();
  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    int? dailyGoal,
  });
}

class MockProfileRepository implements ProfileRepository {
  @override
  Future<UserProfile?> getProfile() async {
    final user = SupabaseService.currentUser;
    final name = user?.userMetadata?['full_name'] as String? ??
        user?.userMetadata?['name'] as String? ??
        user?.email?.split('@').first ??
        'Hugo Vance';
    final email = user?.email ?? 'hugo@bibliophile.me';

    return UserProfile(
      id: user?.id ?? 'mock-user-1',
      displayName: name,
      email: email,
      avatarUrl: user?.userMetadata?['avatar_url'] as String?,
      dailyReadingGoalMin: 20,
      currentStreak: 14,
      createdAt: DateTime.now(),
    );
  }

  @override
  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    int? dailyGoal,
  }) async {
    // In-memory / mock update
  }
}

class SupabaseProfileRepository implements ProfileRepository {
  @override
  Future<UserProfile?> getProfile() async {
    final user = SupabaseService.currentUser;
    if (user == null) return null;

    final res = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (res == null) {
      // Fallback if trigger hasn't fired yet
      return UserProfile(
        id: user.id,
        displayName: user.userMetadata?['full_name'] as String? ??
            user.userMetadata?['name'] as String? ??
            user.email?.split('@').first ??
            'Reader',
        email: user.email ?? '',
        createdAt: DateTime.now(),
      );
    }

    return UserProfile.fromJson(res);
  }

  @override
  Future<void> updateProfile({
    String? displayName,
    String? avatarUrl,
    int? dailyGoal,
  }) async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    final updates = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (displayName != null) updates['display_name'] = displayName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    if (dailyGoal != null) updates['daily_reading_goal_min'] = dailyGoal;

    await SupabaseService.client
        .from('profiles')
        .update(updates)
        .eq('id', user.id);
  }
}

