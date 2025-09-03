import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart'; // Adjust import for your AppModel location

class ChallengesPage extends StatefulWidget {
  const ChallengesPage({super.key});

  @override
  State<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends State<ChallengesPage> {
  bool joined = false;
  final sampleLeaderboard = const [
    {'name': 'Aarav', 'reps': 62},
    {'name': 'Maya', 'reps': 58},
    {'name': 'Zara', 'reps': 55},
    {'name': 'Liam', 'reps': 53},
  ];

  static const Color accent = Color(0xFF00B3FF);

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppModel>(); // Your app data provider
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
              'global_challenges'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: 1.08,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              '🌍',
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Challenge section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: _dec(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'todays_challenge'.tr(),
                    style: TextStyle(
                      color: accent,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                      shadows: [
                        Shadow(
                          color: accent.withOpacity(0.3),
                          blurRadius: 4,
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'max_pushups'.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: accent.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      tr('bracket', args: [app.focusMode]),
                      style: TextStyle(
                        color: accent.withOpacity(0.93),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => setState(() => joined = true),
                      icon: Icon(joined ? Icons.check_circle : Icons.sports_mma, color: joined ? Colors.green : accent),
                      label: Text(
                        joined ? 'joined'.tr() : 'join_challenge'.tr(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.black,
                        elevation: 3,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Leaderboard section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: _dec(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'leaderboard_top_10'.tr(),
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      letterSpacing: 1.02,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DataTable(
                    headingRowColor: MaterialStateProperty.all(accent.withOpacity(0.12)),
                    dataRowColor: MaterialStateProperty.resolveWith<Color?>(
                      (Set<MaterialState> states) {
                        if (states.contains(MaterialState.selected)) {
                          return accent.withOpacity(0.14);
                        }
                        return null; // default
                      },
                    ),
                    columns: [
                      DataColumn(
                        label: Text('rank'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      DataColumn(
                        label: Text('athlete'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      DataColumn(
                        label: Text('reps'.tr(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                    ],
                    rows: [
                      for (int i = 0; i < sampleLeaderboard.length; i++)
                        DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: accent,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                sampleLeaderboard[i]['name'].toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            DataCell(
                              Text(
                                sampleLeaderboard[i]['reps'].toString(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _dec() => BoxDecoration(
        color: const Color(0xFF101422),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x22FFFFFF)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.07),
            blurRadius: 19,
            offset: const Offset(0, 5),
          ),
        ],
      );
}
