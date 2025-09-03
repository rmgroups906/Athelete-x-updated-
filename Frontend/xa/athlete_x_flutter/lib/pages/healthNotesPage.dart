import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../main.dart';

class HealthNotesPage extends StatefulWidget {
  const HealthNotesPage({super.key});

  @override
  State<HealthNotesPage> createState() => _HealthNotesPageState();
}

class _HealthNotesPageState extends State<HealthNotesPage> {
  final List<String> _bodyIssuesOptions = [
    'back_pain',
    'knee_pain',
    'asthma',
    'diabetes',
    'none',
    'other',
  ];

  Set<String> _selectedIssues = {};
  String _otherIssue = '';

  List<Map<String, String>> _medicines = [
    {"name": "", "dosage": "", "frequency": ""}
  ];

  final TextEditingController _doctorAdviceController = TextEditingController();
  bool _underSupervision = false;

  static const Color accent = Color(0xFF00B3FF);

  void _addMedicine() {
    setState(() {
      _medicines.add({"name": "", "dosage": "", "frequency": ""});
    });
  }

  void _removeMedicine(int index) {
    setState(() {
      if (_medicines.length > 1) {
        _medicines.removeAt(index);
      }
    });
  }

  @override
  void dispose() {
    _doctorAdviceController.dispose();
    super.dispose();
  }

  bool _loading = false;

  Future<void> _saveAndContinue() async {
    setState(() {
      _loading = true;
    });

    Map<String, dynamic> data = {
      "body_issues": _selectedIssues.contains("other")
          ? [..._selectedIssues.where((e) => e != "other"), _otherIssue]
          : _selectedIssues.toList(),
      "medicines": _medicines,
      "doctor_advice": _doctorAdviceController.text,
      "under_supervision": _underSupervision,
    };

    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _loading = false;
    });

    Navigator.of(context).pushReplacementNamed('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B101C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B101C),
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
              "tell_us_health".tr(),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 21,
                  letterSpacing: 1.08),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "personalize_workouts".tr(),
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 22),

            Text(
              "body_issues_conditions".tr(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _bodyIssuesOptions.map((issueKey) {
                final bool selected = _selectedIssues.contains(issueKey);
                return FilterChip(
                  label: Text(issueKey.tr()),
                  selected: selected,
                  selectedColor: accent.withOpacity(0.35),
                  backgroundColor: const Color(0x22111122),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (bool value) {
                    setState(() {
                      if (value) {
                        if (issueKey == "none") {
                          _selectedIssues.clear();
                          _selectedIssues.add("none");
                          _otherIssue = '';
                        } else {
                          _selectedIssues.remove("none");
                          _selectedIssues.add(issueKey);
                        }
                      } else {
                        _selectedIssues.remove(issueKey);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            if (_selectedIssues.contains("other")) ...[
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: "please_specify".tr(),
                  labelStyle: const TextStyle(color: Colors.white70),
                  filled: true,
                  fillColor: const Color(0x22111122),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: accent, width: 2),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (v) => _otherIssue = v,
              ),
            ],

            const SizedBox(height: 30),

            Text(
              "current_medicines".tr(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Column(
              children: List.generate(_medicines.length, (index) {
                final med = _medicines[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          decoration: _medicineInputDecoration('name'.tr()),
                          style: const TextStyle(color: Colors.white),
                          onChanged: (val) => setState(() => med['name'] = val),
                          controller: TextEditingController(text: med['name']),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          decoration: _medicineInputDecoration('dosage'.tr()),
                          style: const TextStyle(color: Colors.white),
                          onChanged: (val) => setState(() => med['dosage'] = val),
                          controller: TextEditingController(text: med['dosage']),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          decoration: _medicineInputDecoration('frequency'.tr()),
                          style: const TextStyle(color: Colors.white),
                          onChanged: (val) => setState(() => med['frequency'] = val),
                          controller: TextEditingController(text: med['frequency']),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                        onPressed: () {
                          if (_medicines.length > 1) {
                            setState(() {
                              _medicines.removeAt(index);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                );
              }),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.add),
                label: Text("add_more".tr()),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _addMedicine,
              ),
            ),

            const SizedBox(height: 30),

            Text(
              "doctor_advice_restrictions".tr(),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _doctorAdviceController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "doctor_advice_hint".tr(),
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: const Color(0x22111122),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: accent, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Row(
              children: [
                Switch(
                  value: _underSupervision,
                  onChanged: (v) {
                    setState(() {
                      _underSupervision = v;
                    });
                  },
                  activeColor: accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "under_doctor_supervision".tr(),
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 35),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/dashboard');
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accent.withOpacity(0.6)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                      foregroundColor: accent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text("skip_for_now".tr()),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: FilledButton(
                    onPressed: _loading ? null : _saveAndContinue,
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                    ),
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 3))
                        : Text("save_and_continue".tr()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _medicineInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: const Color(0x22111122),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: accent, width: 2),
      ),
    );
  }
}
