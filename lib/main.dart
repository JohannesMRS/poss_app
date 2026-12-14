import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';


import 'providers/auth_provider.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/product_service.dart';
import 'services/transaction_service.dart';
import 'screens/auth_gate.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/transaction_provider.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const PosApp());
}


class PosApp extends StatelessWidget {
  const PosApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Satu instance ApiService dibagikan ke semua service (urutan penting: dependensi dulu)
        Provider<ApiService>(create: (_) => ApiService()),
        Provider<AuthService>(create: (ctx) => AuthService(ctx.read<ApiService>())),
        Provider<ProductService>(create: (ctx) => ProductService(ctx.read<ApiService>())),
        ChangeNotifierProvider<ProductProvider>(
          create: (ctx)=>ProductProvider(ctx.read<ProductService>()),
        ),
        Provider<TransactionService>(create: (ctx) => TransactionService(ctx.read<ApiService>())),

        ChangeNotifierProvider<CartProvider>(
          create: (ctx) => CartProvider(ctx.read<TransactionService>()),
        ),

        ChangeNotifierProvider<TransactionProvider>(
          create: (ctx) => TransactionProvider(ctx.read<TransactionService>()),
        ),

        // Provider state; ..checkAuth() menjalankan auto-login begitu aplikasi start
        ChangeNotifierProvider<AuthProvider>(
          create: (ctx) => AuthProvider(ctx.read<AuthService>())..checkAuth(),
        ),
      ],
      child: MaterialApp(
        title: 'POS Mobile',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const AuthGate(),
      ),
    );
  }
}
