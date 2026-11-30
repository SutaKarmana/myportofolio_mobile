import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/item_homepage.dart';
import '../models/portfolio_page.dart';
import '../screens/education_form.dart';
import '../screens/education_list_screen.dart';
import '../screens/project_form.dart';
import '../screens/project_list_screen.dart';
import '../services/auth_state.dart';
import 'auth_guard.dart';
import 'left_drawer.dart';

/// Menampilkan kartu aksi berdasarkan model menu yang diterima.
class ItemCard extends StatelessWidget {
  const ItemCard(this.item, {super.key});

  final ItemHomepage item;

  @override
  Widget build(BuildContext context) {
    return Material(
      // Warna kartu diambil dari data menu yang diterima.
      color: item.color,
      elevation: 2,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          if (item.destination == PortfolioPage.project ||
              item.destination == PortfolioPage.education) {
            final loggedIn = await ensureLoggedIn(context);
            if (!context.mounted || !loggedIn) return;
          }

          if (item.name == 'Logout') {
            final auth = context.read<AuthState>();
            final wasLoggedIn = auth.isLoggedIn;
            if (wasLoggedIn) await auth.logout();
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    wasLoggedIn ? 'Berhasil logout.' : 'Kamu belum login.',
                  ),
                ),
              );
            return;
          }

          final messenger = ScaffoldMessenger.of(context);
          messenger.clearSnackBars();
          if (item.destination != PortfolioPage.education &&
              item.destination != PortfolioPage.educationList) {
            messenger.showSnackBar(
              SnackBar(
                backgroundColor: item.color,
                behavior: SnackBarBehavior.floating,
                content: Text('Kamu telah menekan tombol ${item.name}!'),
              ),
            );
          }

          final page = switch (item.destination) {
            PortfolioPage.projectList => const ProjectListScreen(),
            PortfolioPage.educationList => const EducationListScreen(),
            PortfolioPage.project => const ProjectFormPage(
              drawer: LeftDrawer(currentPage: PortfolioPage.project),
            ),
            PortfolioPage.education => const EducationFormPage(
              drawer: LeftDrawer(currentPage: PortfolioPage.education),
            ),
            _ => null,
          };
          // Push mempertahankan beranda agar tombol Back bisa kembali ke sana.
          if (page != null) {
            Navigator.push<void>(
              context,
              MaterialPageRoute<void>(builder: (_) => page),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 10),
              Text(
                item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
