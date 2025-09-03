import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';
import '../widgets/ax_scaffold.dart';

class FocusModePage extends StatelessWidget {
  const FocusModePage({super.key});
  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();

    Widget card(String levelKey, String descKey) {
      final selected = app.focusMode == levelKey;
      return InkWell(
        onTap: () {
          app.focusMode = levelKey;
          app.save();
          app.notifyListeners();
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: selected ? accent.withOpacity(0.16) : const Color(0xFF101422),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: selected ? accent : accent.withOpacity(0.16),
                width: selected ? 2 : 1),
            boxShadow: [
              if (selected)
                BoxShadow(
                  color: accent.withOpacity(0.2),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                )
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected ? accent : Colors.grey,
                size: 28,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      levelKey.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selected ? accent : Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      descKey.tr(),
                      style: TextStyle(
                        color: selected ? Colors.white70 : Colors.grey[400],
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return AXScaffold(
      title: 'focus_mode'.tr(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Logo and heading at top
            Container(
              width: 54,
              height: 54,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accent.withOpacity(0.92), Colors.white.withOpacity(0.28)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.18),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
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
            Text(
              "pick_focus_level".tr(),
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "ai_coaching_desc".tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 22),
            // Stylish cards for each level
            card('beginner', 'desc_beginner'),
            card('intermediate', 'desc_intermediate'),
            card('athlete', 'desc_athlete'),
            const SizedBox(height: 28),
            // Current selection summary
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: accent, size: 23),
                  const SizedBox(width: 8),
                  Text(
                    '${"current".tr()}: ${app.focusMode ?? tr("beginner")}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "update_focus_desc".tr(),
              textAlign: TextAlign.center,
              style: TextStyle(color: accent.withOpacity(0.85), fontSize: 14.5),
            ),
          ],
        ),
      ),
    );
  }
}
