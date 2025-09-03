import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String fitness = 'beginner';
  String mode = 'home';
  String injury = '';

  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accent.withOpacity(0.90), Colors.white.withOpacity(0.34)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.27),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              child: Center(
                child: Image.asset(
                  'assets/images/x.png', // <-- Your logo here!
                  width: 24,
                  height: 24,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Text(
              'profile_setup'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 1.0,
              ),
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 22),
            _dropdown(
              label: 'fitness_level'.tr(),
              value: fitness,
              items: const ['beginner', 'intermediate', 'advanced'],
              onChanged: (v) => setState(() => fitness = v ?? 'beginner'),
              icon: Icons.fitness_center,
            ),
            const SizedBox(height: 12),
            _dropdown(
              label: 'training_mode'.tr(),
              value: mode,
              items: const ['home', 'gym', 'calisthenics', 'athletics'],
              onChanged: (v) => setState(() => mode = v ?? 'home'),
              icon: Icons.sports_gymnastics,
              emoji: mode == 'home'
                  ? '🏠'
                  : mode == 'gym'
                      ? '🏋️'
                      : mode == 'calisthenics'
                          ? '🤸'
                          : '🏃',
            ),
            const SizedBox(height: 12),
            _input(
              label: 'injury_optional'.tr(),
              icon: Icons.healing,
              onChanged: (v) => injury = v,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  final app = context.read<AppModel>();
                  app.program = mode;
                  app.injuryNote = injury;
                  app.save();
                  Navigator.of(context).pushReplacementNamed('/dashboard');
                },
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 1.05,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  elevation: 4,
                  shadowColor: accent.withOpacity(0.23),
                ),
                child: Text('save_and_continue'.tr()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown({
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
    IconData? icon,
    String? emoji,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.10),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        style: const TextStyle(color: Colors.white),
        dropdownColor: Colors.black,
        decoration: InputDecoration(
          prefixIcon: (emoji != null)
              ? Padding(
                  padding: const EdgeInsets.only(left: 12, right: 8, top: 10),
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 21),
                  ),
                )
              : (icon != null ? Icon(icon, color: accent) : null),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[300]),
          filled: true,
          fillColor: Colors.white.withOpacity(0.07),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: accent, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.13), width: 1.2),
          ),
        ),
        items: items
            .map(
              (e) => DropdownMenuItem(
                value: e,
                child: Text(
                  e.tr(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _input({
    required String label,
    required IconData icon,
    required void Function(String) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: accent),
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[300]),
          filled: true,
          fillColor: Colors.white.withOpacity(0.07),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: accent, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.13), width: 1.2),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
