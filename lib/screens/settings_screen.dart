import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // Görünüm bölümü
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'GÖRÜNÜM',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              title: const Text('Karanlık Mod'),
              subtitle: const Text('Uygulama temasını koyu renk yapar'),
              value: themeProvider.isDarkMode,
              onChanged: (value) => themeProvider.toggleTheme(),
              activeThumbColor: Colors.deepPurple,
              secondary: Icon(
                themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: themeProvider.isDarkMode ? Colors.white : Colors.deepPurple,
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Uygulama bilgileri bölümü
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'UYGULAMA BİLGİLERİ',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _buildInfoTile(Icons.app_registration, 'Uygulama Adı', 'DailyFocus'),
                const Divider(height: 1),
                _buildInfoTile(Icons.code, 'Versiyon', '1.0.0'),
                const Divider(height: 1),
                _buildInfoTile(Icons.person, 'Yapımcı', 'MMC'),
                const Divider(height: 1),
                _buildInfoTile(Icons.date_range, 'Son Güncelleme', 'Nisan 2026'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Hakkında bölümü
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'HAKKINDA',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.deepPurple),
                  title: const Text('DailyFocus'),
                  subtitle: const Text('Kişisel üretkenlik uygulamanız'),
                  onTap: () {
                    _showAboutDialog(context);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          Center(
            child: Text(
              '© 2026 MMC - Tüm hakları saklıdır',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.grey[500]
                    : Colors.grey[400],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.deepPurple),
      title: Text(label),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('DailyFocus'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, size: 48, color: Colors.deepPurple),
            SizedBox(height: 16),
            Text(
              'DailyFocus',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text('Versiyon 1.0.0'),
            SizedBox(height: 16),
            Text(
              'Günlük hedeflerinizi planlamak,\n'
                  'görevlerinizi takip etmek ve\n'
                  'alışkanlıklarınızı geliştirmek için\n'
                  'tasarlanmış minimal bir uygulama.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text('© 2026 MMC'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
}