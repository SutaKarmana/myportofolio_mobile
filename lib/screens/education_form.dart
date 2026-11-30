import 'package:http/http.dart' show ClientException;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/education.dart';
import '../navigation/home_navigation.dart';
import '../services/api_client.dart';
import '../services/auth_state.dart';
import '../widgets/auth_guard.dart';
import 'education_list_screen.dart';

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key, this.drawer});

  final Widget? drawer;

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  static const _maxEducationTextLength = 255;
  static final _yearPattern = RegExp(r'^[1-9][0-9]{3}$');
  final _formKey = GlobalKey<FormState>();
  final _startYear = TextEditingController();
  final _endYear = TextEditingController();
  late final _yearChanges = Listenable.merge([_startYear, _endYear]);

  String _institution = '';
  String _program = '';
  String _description = '';
  String _thumbnail = '';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _startYear.dispose();
    _endYear.dispose();
    super.dispose();
  }

  String? _requiredText(String? value, String label) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return '$label wajib diisi.';

    // Hitung karakter Unicode seperti pada batas CharField model Education.
    if (text.runes.length > _maxEducationTextLength) {
      return '$label maksimal $_maxEducationTextLength karakter.';
    }
    return null;
  }

  String? _validateStartYear(String? value) {
    final year = (value ?? '').trim();
    if (year.isEmpty) return 'Tahun mulai wajib diisi.';
    if (_parseYear(year) == null) {
      return 'Masukkan tahun dalam empat digit.';
    }
    return null;
  }

  String? _validateEndYear(String? value) {
    final end = (value ?? '').trim();
    if (end.isEmpty) return null;
    final endYear = _parseYear(end);
    if (endYear == null) return 'Masukkan tahun dalam empat digit.';

    // Bandingkan kedua tahun setelah format tahun mulai dinyatakan valid.
    final startYear = _parseYear(_startYear.text.trim());
    if (startYear != null && endYear < startYear) {
      return 'Tahun selesai tidak boleh sebelum tahun mulai.';
    }
    return null;
  }

  int? _parseYear(String value) =>
      _yearPattern.hasMatch(value) ? int.parse(value) : null;

  String? _validateThumbnail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final uri = Uri.tryParse(text);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        RegExp(r'\s').hasMatch(text)) {
      return 'Masukkan URL gambar dengan http:// atau https://.';
    }
    return null;
  }

  // Tahun saja memberi perkiraan, karena tanggal mulai dan selesai belum diketahui.
  String? _durationMessage(int? start, int? end) {
    if (start == null || end == null || end < start) return null;
    if (end == start) return 'Mulai dan selesai pada tahun yang sama.';
    return 'Perkiraan durasi: ${end - start} tahun';
  }

  String? get _durationPreview => _durationMessage(
    _parseYear(_startYear.text.trim()),
    _parseYear(_endYear.text.trim()),
  );

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final form = _formKey.currentState!;
    if (!form.validate()) return;

    FocusScope.of(context).unfocus();
    form.save();
    final draft = Education(
      institusi: _institution,
      program: _program,
      description: _description,
      startedYear: _parseYear(_startYear.text.trim())!,
      endedYear: _parseYear(_endYear.text.trim()),
      thumbnail: _thumbnail,
    );
    final auth = context.read<AuthState>();

    setState(() => _isSubmitting = true);
    try {
      final loggedIn = await ensureLoggedIn(context);
      if (!mounted || !loggedIn) return;

      final token = auth.token;
      if (token == null) return;
      final saved = await context.read<ApiClient>().createEducation(
        draft,
        token: token,
      );
      if (!mounted) return;

      final openList = await _showSummary(saved);
      if (!mounted) return;
      if (openList == true) {
        // Instans daftar yang baru langsung meminta data terbaru dari Django.
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(builder: (_) => const EducationListScreen()),
        );
      } else {
        form.reset();
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        await auth.logout();
        if (!mounted) return;
        _showMessage('Sesi berakhir. Silakan login dan kirim ulang edukasi.');
        await ensureLoggedIn(context);
      } else {
        _showMessage(
          error.statusCode == 403
              ? 'Hanya pemilik portofolio yang bisa menambah edukasi.'
              : 'Gagal menyimpan edukasi (${error.statusCode}).',
        );
      }
    } on ClientException {
      if (mounted) _showMessage('Gagal terhubung ke server Django.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool?> _showSummary(Education education) {
    final summary = [
      'Institusi: ${education.institusi}',
      'Program Studi: ${education.program}',
      'Tahun Mulai: ${education.startedYear}',
      'Tahun Selesai: ${education.endedYear ?? 'Masih berlangsung'}',
      'Deskripsi: ${education.description}',
      ?_durationMessage(education.startedYear, education.endedYear),
    ].join('\n');
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edukasi berhasil disimpan'),
        content: SingleChildScrollView(child: Text(summary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Lihat daftar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Edukasi'),
        leading: BackButton(
          onPressed: () => returnToPortfolioHome(
            Navigator.of(context),
            isFirstRoute: ModalRoute.of(context)!.isFirst,
          ),
        ),
        actions: [if (widget.drawer != null) const DrawerButton()],
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      drawer: widget.drawer,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Institusi',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => _requiredText(value, 'Institusi'),
                      onSaved: (value) => _institution = (value ?? '').trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !_isSubmitting,
                      decoration: const InputDecoration(
                        labelText: 'Program Studi',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          _requiredText(value, 'Program studi'),
                      onSaved: (value) => _program = (value ?? '').trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !_isSubmitting,
                      controller: _startYear,
                      decoration: const InputDecoration(
                        labelText: 'Tahun Mulai',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: _validateStartYear,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !_isSubmitting,
                      controller: _endYear,
                      decoration: const InputDecoration(
                        labelText: 'Tahun Selesai (opsional)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: _validateEndYear,
                    ),
                    ListenableBuilder(
                      listenable: _yearChanges,
                      builder: (context, child) {
                        final preview = _durationPreview;
                        if (preview == null) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              preview,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !_isSubmitting,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Deskripsi wajib diisi.'
                          : null,
                      onSaved: (value) => _description = (value ?? '').trim(),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'URL gambar (opsional)',
                        border: OutlineInputBorder(),
                      ),
                      validator: _validateThumbnail,
                      onSaved: (value) => _thumbnail = (value ?? '').trim(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: Text(_isSubmitting ? 'Menyimpan...' : 'Simpan'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
