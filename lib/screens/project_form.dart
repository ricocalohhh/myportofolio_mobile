import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/project.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';
import '../widgets/left_drawer.dart';

class ProjectFormPage extends StatefulWidget {
  const ProjectFormPage({super.key});

  @override
  State<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends State<ProjectFormPage> {
  final _key = GlobalKey<FormState>();
  String _title = '';
  String _description = '';
  String _tech = '';
  String _url = '';
  String _image = '';
  bool _busy = false;

  Widget _field(
    String label,
    ValueChanged<String> save, {
    bool url = false,
    int? limit,
    int lines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        maxLines: lines,
        keyboardType: url ? TextInputType.url : null,
        onSaved: (v) => save((v ?? '').trim()),
        validator: (value) {
          final text = (value ?? '').trim();
          if (text.isEmpty) return url ? null : '$label wajib diisi.';
          if (limit != null && text.runes.length > limit) {
            return 'Maksimal $limit karakter.';
          }
          if (url) {
            final uri = Uri.tryParse(text);
            if (uri == null ||
                !['http', 'https'].contains(uri.scheme) ||
                uri.host.isEmpty ||
                RegExp(r'\s').hasMatch(text)) {
              return 'Masukkan URL HTTP atau HTTPS yang valid.';
            }
          }
          return null;
        },
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy || !_key.currentState!.validate()) return;
    _key.currentState!.save();

    final auth = context.read<AuthState>();
    final api = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    try {
      final allowed = await ensureLoggedIn(context);
      if (!allowed || !mounted) return;

      final project = Project(
        title: _title,
        description: _description,
        techStack: _tech,
        projectUrl: _url,
        projectImageUrl: _image,
      );
      final saved = await api.createProject(project, token: auth.token!);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Proyek tersimpan'),
          content: Text('${saved.title}\n${saved.description}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) _key.currentState!.reset();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        auth.clearSession();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Sesi berakhir. Silakan login kembali.'),
          ),
        );
        await ensureLoggedIn(context);
        // Isian tetap ada. Pengguna bisa menekan Simpan lagi.
      } else {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan (${e.statusCode}): ${e.message}'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Gagal menghubungi atau membaca respons API.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Project Form')),
      drawer: const LeftDrawer(),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field('Judul', (v) => _title = v, limit: 255),
            _field('Deskripsi', (v) => _description = v, lines: 4),
            _field('Teknologi', (v) => _tech = v, limit: 255),
            _field(
              'URL proyek (opsional)',
              (v) => _url = v,
              url: true,
              limit: 200,
            ),
            _field(
              'URL gambar (opsional)',
              (v) => _image = v,
              url: true,
              limit: 500,
            ),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? 'Memproses…' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
