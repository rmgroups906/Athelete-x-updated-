import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';
import '../widgets/ax_scaffold.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();
    return AXScaffold(
      title: 'settings'.tr(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo at settings page top for strong branding
            Container(
              width: 54,
              height: 54,
              margin: const EdgeInsets.only(bottom: 18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accent.withOpacity(0.92), Colors.white.withOpacity(0.28)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.24),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  )
                ],
              ),
              child: Center(
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/x.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            // --- Training Mode card ---
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF101422),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withOpacity(0.18)),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.09),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'training_mode'.tr(),
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      value: app.program,
                      dropdownColor: const Color(0xFF101422),
                      style:
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                      icon: Icon(Icons.arrow_drop_down, color: accent),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: accent.withOpacity(0.10),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: accent.withOpacity(0.18)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: accent, width: 2),
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                            value: 'Home', child: Text('home'.tr())),
                        DropdownMenuItem(
                            value: 'Gym', child: Text('gym'.tr())),
                        DropdownMenuItem(
                            value: 'Calisthenics', child: Text('calisthenics'.tr())),
                        DropdownMenuItem(
                            value: 'Athletics', child: Text('athletics'.tr())),
                      ],
                      onChanged: (v) {
                        app.program = v ?? 'Home';
                        app.save();
                        app.notifyListeners();
                      },
                    ),
                  ),
                ],
              ),
            ),
            // --- Privacy card ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF101422),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: accent.withOpacity(0.18)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'privacy'.tr(),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'privacy_description'.tr(),
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
            // --- Future: Add more settings below as desired ---
            const SizedBox(height: 24),
            Icon(Icons.lock_person_outlined, color: accent.withOpacity(0.40), size: 38),
            const SizedBox(height: 7),
            Text(
              'data_private_secure'.tr(),
              style: TextStyle(
                color: accent.withOpacity(0.90),
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
