import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Future<bool> ensureLoggedIn(BuildContext context) async {
  if (context.read<AuthState>().isLoggedIn) return true;

  final navigator = Navigator.of(context);
  final loggedIn = await navigator.push<bool>(
    MaterialPageRoute<bool>(builder: (_) => const LoginScreen()),
  );
  if (loggedIn == true && navigator.mounted) {
    ScaffoldMessenger.of(navigator.context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Login berhasil.')));
  }
  return loggedIn ?? false;
}
