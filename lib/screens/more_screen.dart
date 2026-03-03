import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/settings_provider.dart';
import '../screens/favorites_screen.dart';
import '../widgets/font_size_controls.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Favorites
          _buildMenuItem(
            icon: Icons.favorite,
            title: 'Favorites',
            subtitle: 'View your saved hymns and verses',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FavoritesScreen(),
                ),
              );
            },
          ),
          
          const Divider(),

          // Settings Section
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Settings',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          // Dark Mode Toggle
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return SwitchListTile(
                secondary: Icon(
                  settings.themeMode == ThemeMode.dark
                      ? Icons.dark_mode
                      : Icons.light_mode,
                ),
                title: const Text('Dark Mode'),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (value) {
                  settings.toggleTheme();
                },
              );
            },
          ),

          // Font Size Control
          const ListTile(
            leading: Icon(Icons.format_size),
            title: Text('Font Size'),
            subtitle: FontSizeControls(),
          ),

          // Service Mode
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return SwitchListTile(
                secondary: const Icon(Icons.brightness_4),
                title: const Text('Service Mode'),
                subtitle: const Text('Prevent screen from sleeping'),
                value: settings.serviceMode,
                onChanged: (value) {
                  settings.toggleServiceMode();
                },
              );
            },
          ),

          const Divider(),

          // About Section
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'About',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),

          // About App
          _buildMenuItem(
            icon: Icons.info,
            title: 'About App',
            subtitle: 'Version 1.0.0',
            onTap: () {
              _showAboutDialog();
            },
          ),

          // Share App
          _buildMenuItem(
            icon: Icons.share,
            title: 'Share App',
            subtitle: 'Tell others about SkyVerse',
            onTap: () {
              Share.share(
                'Check out SkyVerse - A beautiful offline hymn and Bible app!\n\n'
                'Download now: [App Store Link]',
              );
            },
          ),

          // Rate App
          _buildMenuItem(
            icon: Icons.star,
            title: 'Rate App',
            subtitle: 'Leave a review',
            onTap: () async {
              final url = Uri.parse(
                'https://play.google.com/store/apps/details?id=com.skyverse.app'
              );
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),

          const Divider(),

          // Contact Us
          _buildMenuItem(
            icon: Icons.email,
            title: 'Contact Us',
            subtitle: 'support@skyverse.com',
            onTap: () async {
              final email = Uri(
                scheme: 'mailto',
                path: 'support@skyverse.com',
                query: 'subject=SkyVerse App Support',
              );
              if (await canLaunchUrl(email)) {
                await launchUrl(email);
              }
            },
          ),

          // Privacy Policy
          _buildMenuItem(
            icon: Icons.privacy_tip,
            title: 'Privacy Policy',
            subtitle: 'Read our privacy policy',
            onTap: () async {
              final url = Uri.parse('https://skyverse.com/privacy');
              if (await canLaunchUrl(url)) {
                await launchUrl(url);
              }
            },
          ),

          const SizedBox(height: 20),

          // Offline Indicator
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.offline_bolt, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Offline Mode: All content available offline',
                  style: TextStyle(color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About SkyVerse'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Icon(
                  Icons.music_note,
                  size: 48,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'SkyVerse is an offline-first Christian hymn and Bible app.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Features:\n'
                '• Sacred Songs & Solos (SS&S)\n'
                '• Litafin Wakoki (LW)\n'
                '• Complete Bible\n'
                '• Cross-referenced hymns\n'
                '• Offline access\n'
                '• Service mode',
              ),
              const SizedBox(height: 16),
              Text(
                'Version: 1.0.0',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}