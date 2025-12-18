import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'settings_model.dart';
import 'settings_service.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _settingsService = SettingsService();
  final AuthService _authService = AuthService();
  final _supabase = Supabase.instance.client;
  SettingsModel _settings = SettingsModel();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsService.loadSettings();
    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }

  Future<void> _updateNotifications(bool value) async {
    await _settingsService.updateNotifications(value);
    _loadSettings();
  }

  Future<void> _updateDarkMode(bool value) async {
    await _settingsService.updateDarkMode(value);
    _loadSettings();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Dark mode setting saved. Restart app to apply.',
          style: GoogleFonts.poppins(),
        ),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  Future<void> _updateLanguage(String language) async {
    await _settingsService.updateLanguage(language);
    _loadSettings();
  }

  Future<void> _clearData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Clear All Data',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'This will delete all your progress, challenges, and profile data from the cloud. This action cannot be undone.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Clear Data',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final userId = _authService.currentUserId;
      if (userId == null) return;

      try {
        // Delete from Supabase
        await _supabase.from('user_progress').delete().eq('user_id', userId);
        await _supabase.from('challenges').delete().eq('user_id', userId);
        await _supabase.from('user_stats').delete().eq('user_id', userId);
        await _supabase.from('badges').delete().eq('user_id', userId);
        // Maybe keep profile or reset XP? 
        // Requirement says "Clear Data", usually implies progress reset.
        await _supabase.from('user_profile').update({
          'xp': 0,
          'level': 1
        }).eq('user_id', userId);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'All data cleared successfully',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green.shade700,
            ),
          );
        }
      } catch (e) {
         if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('Error clearing data: $e'), backgroundColor: Colors.red)
           );
         }
      }
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.poppins()),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Logout',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _authService.signOut();
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error logging out: $e',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade800,
        elevation: 0,
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionTitle('Preferences'),
                _buildSwitchTile(
                  icon: Icons.notifications,
                  title: 'Notifications',
                  subtitle: 'Enable push notifications',
                  value: _settings.notificationsEnabled,
                  onChanged: _updateNotifications,
                ),
                _buildSwitchTile(
                  icon: Icons.dark_mode,
                  title: 'Dark Mode',
                  subtitle: 'Use dark theme',
                  value: _settings.darkMode,
                  onChanged: _updateDarkMode,
                ),
                _buildLanguageSelector(),
                const SizedBox(height: 24),
                _buildSectionTitle('Data'),
                _buildActionTile(
                  icon: Icons.delete_outline,
                  title: 'Clear Data',
                  subtitle: 'Delete all app data',
                  onTap: _clearData,
                  isDestructive: true,
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('Account'),
                _buildActionTile(
                  icon: Icons.logout,
                  title: 'Logout',
                  subtitle: 'Sign out of your account',
                  onTap: _logout,
                  isDestructive: true,
                ),
                const SizedBox(height: 24),
                _buildSectionTitle('About'),
                _buildInfoTile(
                  icon: Icons.info_outline,
                  title: 'About App',
                  subtitle: 'Football Training Academy v1.0.0',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          'About',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        content: Text(
                          'Football Training Academy\n\nVersion 1.0.0\n\nA comprehensive training app for football enthusiasts to improve their skills through tutorials, challenges, and progress tracking.',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('OK', style: GoogleFonts.poppins()),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).brightness == Brightness.dark 
              ? Colors.white 
              : Colors.green.shade800,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDarkMode ? Colors.green.withOpacity(0.3) : Colors.green.shade200, 
            width: 1),
      ),
      child: SwitchListTile(
        secondary: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.green.shade900 : Colors.green.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: isDarkMode ? Colors.greenAccent : Colors.green.shade700),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.green.shade900,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDarkMode ? Colors.white70 : Colors.green.shade600,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeThumbColor: Colors.green.shade700,
      ),
    );
  }

  Widget _buildLanguageSelector() {
    final languages = [
      {'code': 'en', 'name': 'English'},
      {'code': 'es', 'name': 'Spanish'},
      {'code': 'fr', 'name': 'French'},
      {'code': 'de', 'name': 'German'},
    ];

    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDarkMode ? Colors.green.withOpacity(0.3) : Colors.green.shade200, 
            width: 1),
      ),
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.green.shade900 : Colors.green.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.language, color: isDarkMode ? Colors.greenAccent : Colors.green.shade700),
        ),
        title: Text(
          'Language',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.green.shade900,
          ),
        ),
        subtitle: Text(
          languages.firstWhere(
                (lang) => lang['code'] == _settings.language,
                orElse: () => languages[0],
              )['name']
              as String,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDarkMode ? Colors.white70 : Colors.green.shade600,
          ),
        ),
        children: languages.map((lang) {
          final isSelected = lang['code'] == _settings.language;
          return ListTile(
            title: Text(
              lang['name'] as String,
              style: GoogleFonts.poppins(
                color: isSelected
                    ? (isDarkMode ? Colors.greenAccent : Colors.green.shade700)
                    : (isDarkMode ? Colors.white : Colors.green.shade900),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            trailing: isSelected
                ? Icon(Icons.check, color: Colors.green.shade700)
                : null,
            onTap: () {
              _updateLanguage(lang['code'] as String);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDarkMode ? Colors.green.withOpacity(0.3) : Colors.green.shade200, 
            width: 1),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDestructive ? Colors.red.shade100 : Colors.green.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red.shade700 : Colors.green.shade700,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDestructive 
                ? Colors.red.shade700 
                : (isDarkMode ? Colors.white : Colors.green.shade900),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDarkMode ? Colors.white70 : Colors.green.shade600,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.green.shade700,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: isDarkMode ? Colors.green.withOpacity(0.3) : Colors.green.shade200, 
            width: 1),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.green.shade900 : Colors.green.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: isDarkMode ? Colors.greenAccent : Colors.green.shade700),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: isDarkMode ? Colors.white : Colors.green.shade900,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDarkMode ? Colors.white70 : Colors.green.shade600,
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.green.shade700,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
