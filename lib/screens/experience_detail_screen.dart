import 'package:flutter/material.dart';

import '../models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  String _date(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    return '$day/$month/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final item = experience;
    final end = item.endedAt;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengalaman')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(item.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text('Kategori: ${item.category}'),
          Text('Tanggal mulai: ${_date(item.startedAt)}'),
          Text(
            'Tanggal selesai: ${end == null ? "Masih berlangsung" : _date(end)}',
          ),
          const SizedBox(height: 12),
          Text(item.description),
          const SizedBox(height: 12),
          if (item.thumbnail.isNotEmpty) ...[
            Image.network(
              item.thumbnail,
              height: 160,
              fit: BoxFit.contain,
              errorBuilder: (_, error, stack) =>
                  const Text('Gambar tidak dapat ditampilkan.'),
            ),
            SelectableText('URL gambar: ${item.thumbnail}'),
          ] else
            const Text('URL gambar: Tidak diisi'),
          const Divider(),
          Text('Jumlah bintang: ${item.starCount}'),
          Text(
            'Ditandai oleh pengguna saat ini: ${item.isStarred ? "Ya" : "Tidak"}',
          ),
          Text(
            'Pemberi bintang: ${item.starredByNames.isEmpty ? "—" : item.starredByNames}',
          ),
          SelectableText('ID: ${item.id ?? "—"}'),
        ],
      ),
    );
  }
}
