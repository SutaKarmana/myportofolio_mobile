import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/portfolio_page.dart';
import '../navigation/home_navigation.dart';
import '../screens/education_form.dart';
import '../screens/education_list_screen.dart';
import '../screens/project_form.dart';
import '../services/auth_state.dart';
import 'auth_guard.dart';

class LeftDrawer extends StatelessWidget {
  const LeftDrawer({super.key, required this.currentPage});

  final PortfolioPage currentPage;

  Future<void> _navigateTo(BuildContext context, PortfolioPage target) async {
    final navigator = Navigator.of(context);
    final isFirstRoute = ModalRoute.of(context)!.isFirst;
    navigator.pop(); // Tutup drawer sebelum berpindah halaman.
    if (target == currentPage) return;

    if (target == PortfolioPage.home) {
      returnToPortfolioHome(navigator, isFirstRoute: isFirstRoute);
      return;
    }

    if (target == PortfolioPage.project || target == PortfolioPage.education) {
      // Pakai konteks navigator karena drawer sudah ditutup.
      final loggedIn = await ensureLoggedIn(navigator.context);
      if (!loggedIn || !navigator.mounted) return;
    }

    final page = switch (target) {
      PortfolioPage.project => const ProjectFormPage(
        drawer: LeftDrawer(currentPage: PortfolioPage.project),
      ),
      PortfolioPage.education => const EducationFormPage(
        drawer: LeftDrawer(currentPage: PortfolioPage.education),
      ),
      PortfolioPage.educationList => const EducationListScreen(),
      _ => null,
    };
    if (page == null) return;
    navigator.pushReplacement<void, void>(
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final isLoggedIn = auth.isLoggedIn;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF1C1917)),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Portofolio Saya',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Jelajahi proyek dan riwayat pendidikan saya.',
                    style: TextStyle(fontSize: 15, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Beranda'),
            selected: currentPage == PortfolioPage.home,
            onTap: () => _navigateTo(context, PortfolioPage.home),
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Tambah Proyek'),
            selected: currentPage == PortfolioPage.project,
            onTap: () => _navigateTo(context, PortfolioPage.project),
          ),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Lihat Edukasi'),
            selected: currentPage == PortfolioPage.educationList,
            onTap: () => _navigateTo(context, PortfolioPage.educationList),
          ),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Tambah Edukasi'),
            selected: currentPage == PortfolioPage.education,
            onTap: () => _navigateTo(context, PortfolioPage.education),
          ),
          if (isLoggedIn) ...[
            const Divider(indent: 16, endIndent: 16),
            if (auth.username != null)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFF8E9DF),
                  child: Icon(Icons.person_outline, color: Color(0xFFA8442A)),
                ),
                title: Text(
                  auth.username!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Akun yang masuk'),
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Keluar'),
              onTap: () async {
                final auth = context.read<AuthState>();
                Navigator.of(context).pop();
                await auth.logout();
              },
            ),
          ] else
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Masuk'),
              onTap: () async {
                final navigator = Navigator.of(context);
                navigator.pop();
                await ensureLoggedIn(navigator.context);
              },
            ),
        ],
      ),
    );
  }
}
