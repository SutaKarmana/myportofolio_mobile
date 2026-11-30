import 'package:material_ui/material_ui.dart';

/// Kartu yang dapat dipakai ulang untuk setiap informasi identitas.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    required this.content,
    required this.icon,
  });

  final String title;
  final String content;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: const Color(0xFFFFFDF9),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE3D9C9)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        // Menyusun ikon, judul, dan isi identitas secara vertikal.
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFA8442A), size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF6B6459),
              ),
            ),
            const SizedBox(height: 8),
            Text(content, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
