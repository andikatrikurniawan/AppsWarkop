import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'pages/started.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'services/database_service.dart';
import 'services/firebase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService.instance.init();
  await FirebaseService.instance.init();
  runApp(const AppsWarkop());
}

class AppsWarkop extends StatelessWidget {
  const AppsWarkop({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider()..initAuth(),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider()..loadOrdersFromDatabase(),
        ),
      ],
      child: MaterialApp(
        title: 'Warung Dayat',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const StartedPage(),
      ),
    );
  }
}