import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/item_homepage.dart';
import '../models/portfolio_page.dart';
import '../services/auth_state.dart';
import '../widgets/info_card.dart';
import '../widgets/left_drawer.dart';
import '../widgets/project_card.dart';

/// Halaman utama hanya menampilkan profil dan menu, tanpa state lokal.
class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  // Setiap item menyimpan nama, ikon, dan warna untuk satu kartu menu.
  static const items = [
    ItemHomepage(
      'Lihat Proyek',
      Icons.folder_outlined,
      Color(0xFFA8442A),
      destination: PortfolioPage.projectList,
    ),
    ItemHomepage(
      'Tambah Proyek',
      Icons.add_circle_outline,
      Color(0xFF80543B),
      destination: PortfolioPage.project,
    ),
    ItemHomepage(
      'Lihat Edukasi',
      Icons.menu_book_outlined,
      Color(0xFF59674E),
      destination: PortfolioPage.educationList,
    ),
    ItemHomepage(
      'Tambah Edukasi',
      Icons.school_outlined,
      Color(0xFF435F5A),
      destination: PortfolioPage.education,
    ),
    ItemHomepage('Logout', Icons.logout, Color(0xFF50433C)),
  ];

  @override
  Widget build(BuildContext context) {
    final username = context.watch<AuthState>().username;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF6F0),
      appBar: AppBar(
        title: const Text(
          'MyPortfolio',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (username != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.account_circle_outlined, size: 20),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 110),
                    child: Text(
                      username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      drawer: const LeftDrawer(currentPage: PortfolioPage.home),
      // Isi halaman dapat digulir saat lebih tinggi daripada layar.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          // Membatasi lebar konten agar tetap nyaman dibaca di layar besar.
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF9),
                    borderRadius: BorderRadius.circular(12),
                    border: const Border(
                      left: BorderSide(color: Color(0xFFD95D39), width: 5),
                    ),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        child: Image(
                          image: AssetImage('assets/images/profile.jpeg'),
                          width: 76,
                          height: 90,
                          fit: BoxFit.cover,
                          alignment: Alignment(0, -0.35),
                          semanticLabel: 'Foto profil Suta',
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'PORTOFOLIO PRIBADI',
                              style: TextStyle(
                                color: Color(0xFFA8442A),
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Halo, selamat datang!',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1C1917),
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Mahasiswa Sistem Informasi · Universitas Indonesia',
                              style: TextStyle(color: Color(0xFF6B6459)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Lebar kartu profil menyesuaikan ruang yang tersedia.
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    // Dua celah masing-masing 12 piksel disisihkan untuk tiga kartu.
                    final cardWidth = width < 500 ? width : (width - 24) / 3;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: cardWidth,
                          child: const InfoCard(
                            title: 'NPM',
                            content: '2506615993',
                            icon: Icons.badge_outlined,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: const InfoCard(
                            title: 'Name',
                            content: 'I Nyoman Yadnya Suta Karmana',
                            icon: Icons.person_outline,
                          ),
                        ),
                        SizedBox(
                          width: cardWidth,
                          child: const InfoCard(
                            title: 'Class',
                            content: 'PBP F',
                            icon: Icons.school_outlined,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                const Text(
                  'Menu Portofolio',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1C1917),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih menu untuk melihat atau menambah portofolio.',
                  style: TextStyle(color: Color(0xFF6B6459)),
                ),
                const SizedBox(height: 12),
                // Menu menggunakan dua kolom di ruang sempit dan tiga di ruang lebar.
                LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.count(
                      crossAxisCount: constraints.maxWidth < 500 ? 2 : 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      // Tinggi tetap menjaga kartu tidak terlalu besar di web.
                      mainAxisExtent: 160,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      // Mengubah setiap data menu menjadi widget ItemCard.
                      children: items.map((item) => ItemCard(item)).toList(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                // Bagian ini menampilkan pengantar singkat tentang pemilik portofolio.
                Card(
                  margin: EdgeInsets.zero,
                  elevation: 0,
                  color: const Color(0xFFF8E9DF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.article_outlined, color: Color(0xFFA8442A)),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tentang Saya',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1C1917),
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Saya menempuh pendidikan S1 Sistem Informasi '
                                'di Universitas Indonesia. Saya tertarik '
                                'mengeksplorasi bagaimana teknologi dan data '
                                'dapat membantu mengembangkan ide bisnis '
                                'serta mendukung pengambilan keputusan.',
                                style: TextStyle(
                                  color: Color(0xFF6B6459),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
