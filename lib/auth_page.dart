import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final auth = Supabase.instance.client.auth;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit({required bool register}) async {
    final address = emailController.text.trim();
    final secret = passwordController.text;

    if (address.isEmpty || secret.isEmpty) {
      message('Email dan password wajib diisi.');
      return;
    }

    setState(() => busy = true);
    try {
      if (register) {
        final result = await auth.signUp(email: address, password: secret);
        if (result.session == null) {
          message('Cek email verifikasi, lalu kembali dan tekan Masuk.');
        }
      } else {
        await auth.signInWithPassword(email: address, password: secret);
      }
    } on AuthException catch (error) {
      message(error.message);
    } catch (_) {
      message('Permintaan gagal. Periksa koneksi dan coba lagi.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BankSampah SDG12')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
          ), // TextField
          const SizedBox(height: 12),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              border: OutlineInputBorder(),
            ),
          ), // TextField
          const SizedBox(height: 20),
          FilledButton(
            onPressed: busy ? null : () => submit(register: false),
            child: Text(busy ? 'Memproses...' : 'Masuk'),
          ), // FilledButton
          const SizedBox(height: 20),
          OutlinedButton(
            onPressed: busy ? null : () => submit(register: true),
            child: const Text('Daftar'),
          ), // OutlinedButton
        ],
      ), // ListView
    ); // Scaffold
  }
}