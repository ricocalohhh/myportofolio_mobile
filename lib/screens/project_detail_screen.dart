import 'package:flutter/material.dart';

import '../models/project.dart';

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (project.projectImageUrl.isNotEmpty)
            Image.network(
              project.projectImageUrl,
              height: 200,
              fit: BoxFit.contain,
              errorBuilder: (_, error, stack) =>
                  const Text('Gambar tidak dapat dimuat.'),
            ),
          const SizedBox(height: 12),
          Text(project.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(project.description),
          const SizedBox(height: 12),
          Text('Teknologi: ${project.techStack}'),
          if (project.projectUrl.isNotEmpty)
            SelectableText('URL proyek: ${project.projectUrl}'),
        ],
      ),
    );
  }
}
