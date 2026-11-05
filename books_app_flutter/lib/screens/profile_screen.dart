import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/set_password_sheet.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> _savedQuotes = [];

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  Future<void> _loadQuotes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('saved_quotes') ?? [];
    if (!mounted) return;
    setState(() {
      _savedQuotes = raw
          .map((e) => jsonDecode(e) as Map<String, dynamic>)
          .toList()
          .reversed
          .toList();
    });
  }

  Future<void> _clearQuote(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList('saved_quotes') ?? [];
    if (index >= 0 && index < raw.length) {
      final actualIndex = raw.length - 1 - index;
      raw.removeAt(actualIndex);
      await prefs.setStringList('saved_quotes', raw);
      _loadQuotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FolioTheme.surface,
      appBar: AppBar(
        title: const Text(
          'Reader Profile',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            tooltip: 'Set / Update Password',
            icon: const Icon(Icons.key, color: FolioTheme.onSurfaceVariant),
            onPressed: () {
              final email = SupabaseService.currentUser?.email ?? '';
              if (email.isNotEmpty) {
                SetPasswordSheet.show(
                  context,
                  email: email,
                  onCompleted: () => setState(() {}),
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout, color: FolioTheme.onSurfaceVariant),
            onPressed: () async {
              await SupabaseService.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Builder(
                builder: (context) {
                  final user = SupabaseService.currentUser;
                  final displayName = user?.userMetadata?['full_name'] as String? ??
                      user?.userMetadata?['name'] as String? ??
                      user?.email?.split('@').first ??
                      'Hugo Vance';
                  final email = user?.email ?? 'hugo@bibliophile.me';
                  final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'H';

                  return Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: FolioTheme.primary,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: FolioTheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 12,
                              color: FolioTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Reading Metrics Bento
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: FolioTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: FolioTheme.borderLinen),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildMetric('14', 'Day Streak'),
                    _buildDivider(),
                    _buildMetric('32m', 'Today'),
                    _buildDivider(),
                    _buildMetric('${_savedQuotes.length}', 'Marginalia'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Notion-Style Marginalia & Saved Quotes
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.format_quote, size: 20, color: FolioTheme.primary),
                      SizedBox(width: 6),
                      Text(
                        'Saved Quotes & Marginalia',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: FolioTheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_savedQuotes.length} quotes',
                    style: const TextStyle(fontSize: 12, color: FolioTheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            _savedQuotes.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                    child: Center(
                      child: Column(
                        children: const [
                          Icon(Icons.edit_note, size: 40, color: FolioTheme.borderLinen),
                          SizedBox(height: 8),
                          Text(
                            'No marginalia yet.\nBookmark lines during lyrics reading mode to save them.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: FolioTheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _savedQuotes.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final quote = _savedQuotes[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: FolioTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: FolioTheme.borderLinen),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '“${quote['text']}”',
                              style: const TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                height: 1.5,
                                color: FolioTheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${quote['author']} • ${quote['book']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: FolioTheme.onSurfaceVariant,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 16),
                                  color: FolioTheme.onSurfaceVariant,
                                  onPressed: () => _clearQuote(index),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetric(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: FolioTheme.onSurface,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: FolioTheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 28,
      color: FolioTheme.borderLinen,
    );
  }
}

