import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/education.dart';
import '../services/api_client.dart';

class EducationDetailScreen extends StatefulWidget {
  const EducationDetailScreen({super.key, required this.educationId});

  final String educationId;

  @override
  State<EducationDetailScreen> createState() => _EducationDetailScreenState();
}

class _EducationDetailScreenState extends State<EducationDetailScreen> {
  late Future<Education> _educationFuture;

  @override
  void initState() {
    super.initState();
    _educationFuture = context.read<ApiClient>().getEducation(
      widget.educationId,
    );
  }

  void _reload() {
    setState(() {
      _educationFuture = context.read<ApiClient>().getEducation(
        widget.educationId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Edukasi')),
      body: FutureBuilder<Education>(
        future: _educationFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final education = snapshot.data;
          if (education == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat detail edukasi.'),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final end = education.endedYear?.toString() ?? 'Masih berlangsung';
          final thumbnail = education.thumbnail.trim();
          final thumbnailUri = Uri.tryParse(thumbnail);
          // Path statis dari API mengacu ke server Django.
          final imageUrl = thumbnail.isEmpty || thumbnailUri == null
              ? null
              : Uri.parse(context.read<ApiClient>().baseUrl)
                    .resolveUri(thumbnailUri)
                    .toString();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (imageUrl != null) ...[
                Image.network(
                  imageUrl,
                  height: 180,
                  fit: BoxFit.contain,
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (_, _, _) => const Text('Gambar gagal dimuat.'),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                education.institusi,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('Program studi: ${education.program}'),
              const SizedBox(height: 12),
              Text('Tahun mulai: ${education.startedYear}'),
              Text('Tahun selesai: $end'),
              const SizedBox(height: 12),
              Text(education.description),
              const SizedBox(height: 12),
              if (imageUrl != null) SelectableText('URL gambar: $imageUrl'),
              SelectableText('ID: ${education.id ?? widget.educationId}'),
            ],
          );
        },
      ),
    );
  }
}
