import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../services/api.dart'; // 🔹 use API service

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final formKey = GlobalKey<FormState>();
  final data = <String, dynamic>{
    'name': '',
    'email': '',
    'phone': '',
    'password': '',
    'gender': '',
    'age': '',
    'weight': '',
    'height': '',
    'goal': ''
  };

  bool loading = false; // 🔹 show loader
  static const Color accent = Color(0xFF00B3FF);

  Future<void> _handleSignup() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => loading = true);
    try {
      final result = await ApiService.signup(
        data['name'],
        data['email'],
        data['password'],
      );

      // store user into AuthModel
      final auth = context.read<AuthModel>();
      await auth.signup(data);

      // ✅ save token if backend sends one
      if (result.containsKey("token")) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("auth_token", result["token"]);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed('/profile');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Signup failed: $e")),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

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
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [accent.withOpacity(0.85), Colors.white.withOpacity(0.36)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Center(
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/x.png',
                    width: 22,
                    height: 22,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'create_account'.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 21,
                letterSpacing: 1.1,
              ),
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(19),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              const SizedBox(height: 10),
              _input('full_name'.tr(), 'name', icon: Icons.person),
              _input('email'.tr(), 'email', icon: Icons.email),
              _input('mobile'.tr(), 'phone', icon: Icons.phone),
              _input('password'.tr(), 'password', icon: Icons.lock, obscure: true),
              _dropdown('gender'.tr(), 'gender', ['male'.tr(), 'female'.tr(), 'other'.tr()]),
              _input('age'.tr(), 'age', icon: Icons.cake),
              _input('weight_kg'.tr(), 'weight', icon: Icons.monitor_weight),
              _input('height_cm'.tr(), 'height', icon: Icons.height),
              _dropdown('fitness_goal'.tr(), 'goal', [
                'lose_fat'.tr(),
                'build_muscle'.tr(),
                'endurance'.tr(),
                'calisthenics_skills'.tr()
              ]),
              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: loading ? null : _handleSignup,
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                      letterSpacing: 0.7,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                    elevation: 4,
                    shadowColor: accent.withOpacity(0.28),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.black)
                      : Text('continue'.tr()),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'already_user'.tr(),
                    style: TextStyle(
                      color: Colors.grey[300],
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                    child: Text(
                      'login'.tr(),
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input(String label, String key, {bool obscure = false, IconData? icon}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: TextFormField(
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          prefixIcon: icon != null ? Icon(icon, color: accent) : null,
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
            borderSide: BorderSide(color: Colors.white.withOpacity(0.14), width: 1.2),
          ),
        ),
        onChanged: (v) => data[key] = v,
        validator: (v) {
          if ((v == null || v.isEmpty) && key != 'phone') {
            return "$label required";
          }
          return null;
        },
      ),
    );
  }

  Widget _dropdown(String label, String key, List<String> items) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: DropdownButtonFormField<String>(
        style: const TextStyle(color: Colors.white),
        dropdownColor: Colors.black,
        decoration: InputDecoration(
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
            borderSide: BorderSide(color: Colors.white.withOpacity(0.14), width: 1.2),
          ),
        ),
        items: items
            .map((e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(color: Colors.white)),
                ))
            .toList(),
        onChanged: (v) => data[key] = v,
      ),
    );
  }
}
