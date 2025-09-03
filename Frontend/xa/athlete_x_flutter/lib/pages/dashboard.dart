import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';
import '../widgets/ax_scaffold.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();

    return AXScaffold(
      title: 'dashboard'.tr(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Logo at the top in glowing blue circle
            Center(
              child: Container(
                width: 74,
                height: 74,
                margin: const EdgeInsets.only(bottom: 22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [accent.withOpacity(0.95), Colors.white.withOpacity(0.4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(0.24),
                      blurRadius: 26,
                      offset: const Offset(0, 10),
                    )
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
            Center(
              child: Text(
                'welcome_back'.tr(),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                tr('program_focus', args: [app.program, app.focusMode]),
                style: const TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
            const SizedBox(height: 20),

            // KPI and navigation/action cards — all unified in style/width
            _dashboardCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('perfect_reps'.tr(),
                      style: TextStyle(color: Colors.grey[300], fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Text(
                    app.perfectReps.toString(),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ],
              ),
              accent: accent,
            ),
            _dashboardCard(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                splashColor: accent.withOpacity(0.18),
                onTap: () => Navigator.of(context).pushNamed('/workout'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('start_workout'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('workout_subtitle'.tr(), style: TextStyle(color: Colors.grey[400])),
                  ],
                ),
              ),
              accent: accent,
            ),
            _dashboardCard(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                splashColor: accent.withOpacity(0.18),
                onTap: () => Navigator.of(context).pushNamed('/progress'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('track_progress'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('progress_subtitle'.tr(), style: TextStyle(color: Colors.grey[400])),
                  ],
                ),
              ),
              accent: accent,
            ),
            _dashboardCard(
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                splashColor: accent.withOpacity(0.18),
                onTap: () => Navigator.of(context).pushNamed('/program'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('weekly_plan'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('weekly_plan_subtitle'.tr(), style: TextStyle(color: Colors.grey[400])),
                  ],
                ),
              ),
              accent: accent,
            ),
            _dashboardCard(
              accent: accent,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('todays_global_challenge'.tr(),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(
                          'challenge_description'.tr(),
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pushNamed('/challenges'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        letterSpacing: 0.4,
                      ),
                      elevation: 0,
                    ),
                    child: Text('join'.tr()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboardCard({
    required Widget child,
    required Color accent,
  }) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.025),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accent.withOpacity(0.19), // Ensures electric blue accent
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}
