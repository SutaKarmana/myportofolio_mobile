import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  // Menjalankan MyApp sebagai widget awal aplikasi.
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => ApiClient()),
        ChangeNotifierProvider<AuthState>(
          create: (context) => AuthState(context.read<ApiClient>()),
        ),
      ],
      child: MaterialApp(
        title: 'MyPortfolio',
        // Menentukan tema Material yang digunakan oleh halaman aplikasi.
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFA8442A),
            surface: const Color(0xFFFFFDF9),
          ),
          scaffoldBackgroundColor: const Color(0xFFFAF6F0),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFAF6F0),
            foregroundColor: Color(0xFF1C1917),
            surfaceTintColor: Colors.transparent,
            titleTextStyle: TextStyle(
              color: Color(0xFF1C1917),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFFFFFDF9),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE3D9C9)),
            ),
          ),
          useMaterial3: true,
        ),
        home: const MyHomePage(), // Halaman yang pertama kali ditampilkan.
      ),
    );
  }
}
