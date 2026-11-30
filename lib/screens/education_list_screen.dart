import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/education.dart';
import '../models/portfolio_page.dart';
import '../services/api_client.dart';
import '../widgets/left_drawer.dart';
import 'education_detail_screen.dart';

enum _EducationFilter {
  all('Semua'),
  ongoing('Berlangsung'),
  completed('Selesai');

  const _EducationFilter(this.label);

  final String label;
}

class EducationListScreen extends StatefulWidget {
  const EducationListScreen({super.key});

  @override
  State<EducationListScreen> createState() => _EducationListScreenState();
}

class _EducationListScreenState extends State<EducationListScreen> {
  late Future<List<Education>> _educationsFuture;
  _EducationFilter _filter = _EducationFilter.all;

  @override
  void initState() {
    super.initState();
    _educationsFuture = context.read<ApiClient>().getEducations();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getEducations();
    setState(() {
      _educationsFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder menampilkan status gagal dari request ini.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Edukasi')),
      drawer: const LeftDrawer(currentPage: PortfolioPage.educationList),
      body: FutureBuilder<List<Education>>(
        future: _educationsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Gagal memuat riwayat edukasi.'),
                  TextButton(
                    onPressed: _reload,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          final entries = snapshot.data ?? const <Education>[];
          // Kelompokkan hasil yang sudah dimuat agar pemilihan filter tidak meminta data lagi.
          final entriesByFilter = {
            _EducationFilter.all: entries,
            _EducationFilter.ongoing: entries
                .where((entry) => entry.endedYear == null)
                .toList(),
            _EducationFilter.completed: entries
                .where((entry) => entry.endedYear != null)
                .toList(),
          };
          final visibleEntries = entriesByFilter[_filter]!;
          final theme = Theme.of(context);
          final colors = theme.colorScheme;

          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount:
                  1 + (visibleEntries.isEmpty ? 1 : visibleEntries.length),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        for (final filter in _EducationFilter.values)
                          ChoiceChip(
                            label: Text(
                              '${filter.label} (${entriesByFilter[filter]!.length})',
                            ),
                            selected: _filter == filter,
                            onSelected: (selected) {
                              if (selected) setState(() => _filter = filter);
                            },
                          ),
                      ],
                    ),
                  );
                }

                if (visibleEntries.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        entries.isEmpty
                            ? 'Belum ada data edukasi.'
                            : 'Belum ada edukasi dengan status ini.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final education = visibleEntries[index - 1];
                final id = education.id;
                final isOngoing = education.endedYear == null;
                final end = education.endedYear?.toString() ?? 'Sekarang';
                return Card(
                  child: ListTile(
                    title: Text(education.institusi),
                    isThreeLine: true,
                    subtitle: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(education.program),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text('${education.startedYear}–$end'),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: isOngoing
                                    ? colors.secondaryContainer
                                    : colors.tertiaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                child: Text(
                                  isOngoing
                                      ? _EducationFilter.ongoing.label
                                      : _EducationFilter.completed.label,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: isOngoing
                                        ? colors.onSecondaryContainer
                                        : colors.onTertiaryContainer,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    trailing: id == null
                        ? null
                        : const Icon(Icons.chevron_right),
                    onTap: id == null
                        ? null
                        : () => Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  EducationDetailScreen(educationId: id),
                            ),
                          ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
