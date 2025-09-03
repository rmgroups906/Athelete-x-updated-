import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';
import '../widgets/ax_scaffold.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  static const accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();
    final double cardSpacing = 16;

    return AXScaffold(
      title: 'progress'.tr(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Glowing logo at top
            Center(
              child: Container(
                width: 66,
                height: 66,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [accent.withOpacity(0.93), Colors.white.withOpacity(0.38)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.21),
                      blurRadius: 15,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/x.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            // KPI cards in 2-column layout
            LayoutBuilder(
              builder: (context, constraints) {
                double cardWidth = (constraints.maxWidth - cardSpacing) / 2;
                return Wrap(
                  spacing: cardSpacing,
                  runSpacing: cardSpacing,
                  children: [
                    _kpi('total_calories'.tr(), app.calories.toString(), cardWidth),
                    _kpi('total_minutes'.tr(), app.minutes.toString(), cardWidth),
                    _kpi('perfect_reps'.tr(), app.perfectReps.toString(), cardWidth),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.025),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withOpacity(0.19), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.08),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'achievements'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: accent,
                      fontSize: 18,
                      letterSpacing: 0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('streak_days'.tr(args: [app.streak.toString()]),
                      style: const TextStyle(fontSize: 15, color: Colors.white)),
                  Text('first_workout_completed'.tr(),
                      style: const TextStyle(fontSize: 15, color: Colors.white)),
                  Text('perfect_50_reps'.tr(),
                      style: const TextStyle(fontSize: 15, color: Colors.white)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpi(String title, String val, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.025),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.19), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          const SizedBox(height: 7),
          Text(val,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }
}
