import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';  // Add this import

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  Widget _card(String title, String subtitle, IconData icon, Color accent, BuildContext context, {String? extraContent}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white.withOpacity(0.07), accent.withOpacity(0.12)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withOpacity(0.20), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent.withOpacity(0.32), Colors.white.withOpacity(0.27)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: accent, size: 38),
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.grey[300],
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (extraContent != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    extraContent,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // New: Language selector dropdown (placed at top of the page content)
  Widget _languageSelector(BuildContext context) {
    return DropdownButton<Locale>(
      dropdownColor: Colors.black87,
      value: context.locale,
      iconEnabledColor: Colors.white,
      underline: Container(height: 1, color: Colors.white54),
      items: const [
        Locale('en'),
        Locale('hi'),
        Locale('bn'),
        Locale('ta'),
        Locale('te'),
        Locale('gu'),
        
      ].map((locale) {
        String languageLabel;
        switch (locale.languageCode) {
          case 'en':
            languageLabel = 'English';
            break;
          case 'hi':
            languageLabel = 'हिन्दी';
            break;
          case 'bn':
            languageLabel = 'বাংলা';
            break;
          case 'ta':
            languageLabel = 'தமிழ்';
            break;
          case 'te':
            languageLabel = 'తెలుగు';
            break;
          case 'gu':
            languageLabel = 'ગુજરાતી';
            break;
          
          default:
            languageLabel = locale.languageCode;
        }
        return DropdownMenuItem(
          value: locale,
          child: Text(languageLabel, style: const TextStyle(color: Colors.white)),
        );
      }).toList(),
      onChanged: (Locale? newLocale) {
        if (newLocale != null) {
          context.setLocale(newLocale);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF00B3FF);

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
            const SizedBox(width: 11),
            const Text(
              'ATHLETE X',
              style: TextStyle(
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
        padding: const EdgeInsets.symmetric(horizontal: 17.0, vertical: 12),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add language selector dropdown here (top of the page)
            _languageSelector(context),
            const SizedBox(height: 12),

            // Translate below text using key 'onboarding.description' from JSON
            Text(
              tr('onboarding.description'),
              style: TextStyle(
                color: Colors.grey[300],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),

            // Replace all hardcoded strings with translations using keys
            _card(
              tr('onboarding.ai_form_tracking.title'),
              tr('onboarding.ai_form_tracking.subtitle'),
              Icons.visibility,
              accent,
              context,
              extraContent: tr('onboarding.ai_form_tracking.extra'),
            ),
            _card(
              tr('onboarding.focus_mode.title'),
              tr('onboarding.focus_mode.subtitle'),
              Icons.bolt,
              accent,
              context,
              extraContent: tr('onboarding.focus_mode.extra'),
            ),
            _card(
              tr('onboarding.hybrid_training.title'),
              tr('onboarding.hybrid_training.subtitle'),
              Icons.sports_gymnastics,
              accent,
              context,
              extraContent: tr('onboarding.hybrid_training.extra'),
            ),
            _card(
              tr('onboarding.community_support.title'),
              tr('onboarding.community_support.subtitle'),
              Icons.people_alt_outlined,
              accent,
              context,
              extraContent: tr('onboarding.community_support.extra'),
            ),
            _card(
              tr('onboarding.progress_tracking.title'),
              tr('onboarding.progress_tracking.subtitle'),
              Icons.show_chart,
              accent,
              context,
              extraContent: tr('onboarding.progress_tracking.extra'),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushNamed('/signup'),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 1.05,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  elevation: 5,
                  shadowColor: accent.withOpacity(0.33),
                ),
                child: Text(tr('onboarding.get_started')), // translated button label
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
