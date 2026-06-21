import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.language, size: 80, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                Text(
                  'Türk Dilleri Sistemi',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'E-posta',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 24),
                _loading
                    ? const CircularProgressIndicator()
                    : Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _signInWithEmail,
                      icon: const Icon(Icons.login),
                      label: const Text('Giriş Yap'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _signUpWithEmail,
                      icon: const Icon(Icons.person_add),
                      label: const Text('Hesap Oluştur'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _signInWithGoogle,
                      icon: const Icon(Icons.g_mobiledata),
                      label: const Text('Google ile Giriş Yap / Kayıt Ol'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 48),
                        side: const BorderSide(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _signInWithEmail() async {
    setState(() => _loading = true);
    final error = await _auth.signInWithEmail(_emailCtrl.text, _passCtrl.text);
    setState(() => _loading = false);
    if (error != null) _showError(error);
  }

  Future<void> _signUpWithEmail() async {
    setState(() => _loading = true);
    final error = await _auth.signUpWithEmail(_emailCtrl.text, _passCtrl.text);
    setState(() => _loading = false);
    if (error != null) _showError(error);
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    final error = await _auth.signInWithGoogle();
    setState(() => _loading = false);
    if (error != null && error != 'user-cancelled') _showError(error);
  }

  void _showError(String code) {
    final messages = {
      'invalid-email': 'Geçersiz e‑posta adresi.',
      'user-not-found': 'Bu e‑posta kayıtlı değil.',
      'wrong-password': 'Şifre hatalı.',
      'email-already-in-use': 'Bu e‑posta zaten kayıtlı.',
      'weak-password': 'Şifre en az 6 karakter olmalı.',
      'google-sign-in-failed': 'Google ile giriş başarısız oldu.',
    };
    final msg = messages[code] ?? 'Hata kodu: $code';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}