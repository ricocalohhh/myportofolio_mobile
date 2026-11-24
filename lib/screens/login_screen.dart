import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/api_client.dart';
import '../services/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _key = GlobalKey<FormState>();
  String _username = '';
  String _password = '';
  String? _error;
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy || !_key.currentState!.validate()) return;
    _key.currentState!.save();
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      await context.read<AuthState>().login(_username, _password);
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(
          () => _error = 'Login gagal (${e.statusCode}). Periksa akunmu.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Tidak dapat menghubungi API login.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Username'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Isi username.' : null,
              onSaved: (v) => _username = v!.trim(),
            ),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
              validator: (v) => (v ?? '').isEmpty ? 'Isi password.' : null,
              onSaved: (v) => _password = v!,
            ),
            if (_error != null) Text(_error!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Memproses…' : 'Masuk'),
            ),
          ],
        ),
      ),
    );
  }
}
