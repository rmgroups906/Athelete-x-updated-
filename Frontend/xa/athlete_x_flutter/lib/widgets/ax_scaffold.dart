import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';

class AXScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;

  const AXScaffold({super.key, required this.title, required this.body, this.actions});

  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthModel>();
    return Scaffold(
      backgroundColor: const Color(0xFF0B101C), // Dark navy background
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B101C), // match scaffold background
        elevation: 0,
        title: Row(
          children: [
            Text(
              'athlete'.tr(),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
            Text(
              'x'.tr(),
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: accent.withOpacity(0.5)),
              ),
              child: Text(
                'ai_trainer'.tr(),
                style: TextStyle(
                  fontSize: 12,
                  color: accent.withOpacity(0.85),
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          ],
        ),
        actions: actions,
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF0B101C),
        child: ListView(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: accent.withOpacity(0.15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'athlete_x'.tr(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    auth.isAuthed ? (auth.user?['email'] ?? '') : 'guest'.tr(),
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            _tile(context, Icons.dashboard, 'dashboard'.tr(), '/dashboard'),
            _tile(context, Icons.favorite, 'health'.tr(), '/health'),
            _tile(context, Icons.calendar_today, 'program'.tr(), '/program'),
            _tile(context, Icons.videocam, 'ai_workout'.tr(), '/workout'),
            _tile(context, Icons.show_chart, 'progress'.tr(), '/progress'),
            _tile(context, Icons.public, 'challenges'.tr(), '/challenges'),
            _tile(context, Icons.people, 'community'.tr(), '/community'),
            _tile(context, Icons.settings, 'settings'.tr(), '/settings'),
            _tile(context, Icons.bolt, 'focus_mode'.tr(), '/focus'),
            const Divider(color: Colors.white24, thickness: 0.5),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: Text('logout'.tr(), style: const TextStyle(color: Colors.redAccent)),
              onTap: () {
                context.read<AuthModel>().logout();
                Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
              },
            ),
          ],
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.topCenter,
        color: const Color(0xFF0B101C), // match background to prevent color shift
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: body,
        ),
      ),
    );
  }

  ListTile _tile(BuildContext context, IconData icon, String label, String route) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(label, style: const TextStyle(color: Colors.white70)),
      onTap: () => Navigator.of(context).pushNamed(route),
      hoverColor: accent.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }
}
