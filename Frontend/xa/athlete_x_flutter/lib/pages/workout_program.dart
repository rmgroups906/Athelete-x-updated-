import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';
import '../widgets/ax_scaffold.dart';

class WorkoutProgramPage extends StatelessWidget {
  const WorkoutProgramPage({super.key});

  static const accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();
    final today = {
      'home': [
        'squats_x15'.tr(),
        'pushups_x10'.tr(),
        'plank_30s'.tr()
      ],
      'gym': [
        'back_squat_5x5'.tr(),
        'bench_press_5x5'.tr(),
        'row_4x8'.tr()
      ],
      'calisthenics': [
        'pullups_4x6'.tr(),
        'dips_4x8'.tr(),
        'l_sit_3x20s'.tr()
      ],
      'athletics': [
        'warmup_10m'.tr(),
        'sprints_6x60m'.tr(),
        'jumps_5x5'.tr()
      ],
    }[app.program.toLowerCase()] ?? [];

    return AXScaffold(
      title: tr('program_title_args', args: [app.program]),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 66,
                height: 66,
                margin: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [accent.withOpacity(0.92), Colors.white.withOpacity(0.4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.22),
                      blurRadius: 18,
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
            _programSection(
              title: 'todays_workout'.tr(),
              icon: Icons.fitness_center,
              accent: accent,
              contentWidgets: [
                ...today.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('• $e', style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pushNamed('/workout'),
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize: const Size.fromHeight(45),
                    ),
                    child: Text('start_workout'.tr()),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
            const SizedBox(height: 24),
            _programSection(
              title: 'weekly_plan'.tr(),
              icon: Icons.calendar_month,
              accent: accent,
              contentWidgets: const [
                SizedBox(height: 4),
                Text('• Day 1 • Strength', style: TextStyle(color: Colors.white, fontSize: 16)),
                Text('• Day 2 • Conditioning', style: TextStyle(color: Colors.white, fontSize: 16)),
                Text('• Day 3 • Skills', style: TextStyle(color: Colors.white, fontSize: 16)),
                Text('• Day 4 • Mobility/Recovery', style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 24),
            _programSection(
              title: 'skills_unlock'.tr(),
              icon: Icons.star,
              accent: accent,
              contentWidgets: const [
                SizedBox(height: 4),
                Text('• Perfect Squat • 100 reps', style: TextStyle(color: Colors.white, fontSize: 16)),
                Text('• Push-up Streak • 7 days', style: TextStyle(color: Colors.white, fontSize: 16)),
                Text('• 5km Run • under 30 min', style: TextStyle(color: Colors.white, fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _programSection({
    required String title,
    required IconData icon,
    required Color accent,
    required List<Widget> contentWidgets,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.025),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.19), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 26),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: accent,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...contentWidgets,
        ],
      ),
    );
  }
}
