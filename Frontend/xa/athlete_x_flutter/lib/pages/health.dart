import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';

class HealthPage extends StatelessWidget {
  const HealthPage({super.key});

  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>();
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
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/x.png',
                    width: 24,
                    height: 24,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'health_wellness'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: 1.08,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _kpi('bmi'.tr(), app.bmi?.toStringAsFixed(1) ?? '—'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _kpi('body_fat'.tr(), app.bodyFat?.toStringAsFixed(1) ?? '—'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _kpi('resting_hr'.tr(), app.rhr?.toString() ?? '—'),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('daily_stats'.tr(),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accent,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  _numField(context, 'hydration_glasses'.tr(), app.hydration.toString(), (v) {
                    app.hydration = int.tryParse(v) ?? app.hydration;
                    app.save();
                    app.notifyListeners();
                  }),
                  _numField(context, 'sleep_hours'.tr(), app.sleepHours.toString(), (v) {
                    app.sleepHours = double.tryParse(v) ?? app.sleepHours;
                    app.save();
                    app.notifyListeners();
                  }),
                  _numField(context, 'stress_level'.tr(), app.stress.toString(), (v) {
                    app.stress = int.tryParse(v) ?? app.stress;
                    app.save();
                    app.notifyListeners();
                  }),
                ],
              ),
            ),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('injury_recovery'.tr(),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accent,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  Text(
                    'injury_note_desc'.tr(),
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    initialValue: app.injuryNote,
                    maxLines: 5,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'injury_note_hint'.tr(),
                      filled: true,
                      fillColor: accent.withOpacity(0.08),
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(color: accent.withOpacity(0.17)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: BorderSide(color: accent.withOpacity(0.14)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                        borderSide: const BorderSide(color: accent, width: 2),
                      ),
                    ),
                    onChanged: (v) {
                      app.injuryNote = v;
                      app.save();
                    },
                  ),
                ],
              ),
            ),
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('energy_score'.tr(),
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: accent,
                          fontSize: 16)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      app.energyScore.toString(),
                      style: TextStyle(
                        fontSize: 54,
                        fontWeight: FontWeight.w900,
                        color: accent,
                        shadows: [
                          Shadow(color: accent.withOpacity(0.18), blurRadius: 20),
                        ],
                      ),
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

  Widget _kpi(String title, String val) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0x27112135),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withOpacity(0.16)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.08),
            blurRadius: 9,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey[300], fontSize: 13)),
          const SizedBox(height: 4),
          Text(val, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF101422),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: accent.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.09),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _numField(BuildContext ctx, String label, String initial, Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: TextFormField(
        initialValue: initial,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[300]),
          filled: true,
          fillColor: accent.withOpacity(0.08),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: accent, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide(color: accent.withOpacity(0.23), width: 1.2),
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}
