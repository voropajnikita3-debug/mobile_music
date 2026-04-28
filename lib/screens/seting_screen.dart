import 'package:flutter/material.dart';
import '../main.dart'; // Доступ к классу User и HolyMusicApp

class SettingsTab extends StatelessWidget {
  final User user;
  final VoidCallback onLogout;

  const SettingsTab({super.key, required this.user, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 20),
        Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).primaryColor,
            child: Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(height: 15),
        Center(child: Text(user.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 24))),
        Center(child: Text(user.email, style: Theme.of(context).textTheme.bodyMedium)),
        
        const SizedBox(height: 40),
        _buildListTile(
          context, 
          icon: Icons.dark_mode, 
          title: "Темная тема", 
          trailing: Switch(
            value: isDark, 
            activeColor: Theme.of(context).primaryColor,
            onChanged: (val) {
              HolyMusicApp.of(context).changeTheme(val ? ThemeMode.dark : ThemeMode.light);
            }
          )
        ),
        _buildListTile(context, icon: Icons.equalizer, title: "Эквалайзер (Скоро)"),
        _buildListTile(context, icon: Icons.download_done, title: "Скачанные треки"),
        _buildListTile(context, icon: Icons.info_outline, title: "О приложении", subtitle: "Версия 1.0 Premium"),
        
        const SizedBox(height: 30),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent.withOpacity(0.1),
            foregroundColor: Colors.redAccent,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            minimumSize: const Size(double.infinity, 50)
          ),
          onPressed: onLogout,
          child: const Text("Выйти из аккаунта", style: TextStyle(fontWeight: FontWeight.bold)),
        )
      ],
    );
  }

  Widget _buildListTile(BuildContext context, {required IconData icon, required String title, String? subtitle, Widget? trailing}) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: subtitle != null ? Text(subtitle, style: Theme.of(context).textTheme.bodyMedium) : null,
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    );
  }
}