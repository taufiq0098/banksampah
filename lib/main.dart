import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_page.dart';
import 'setoran_page.dart';
import 'startup_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_KEY');
  if (url.isEmpty || key.isEmpty) {
    runApp(const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Isi URL dan key melalui dart-define.')),
      ),
    ));
    return;
  }
  runApp(StartupPage(
    initialize: () async {
      await Supabase.initialize(url: url, publishableKey: key);
    },
    ready: const BankSampahApp(),
  ));
}

class BankSampahApp extends StatefulWidget {
  const BankSampahApp({super.key});

  @override
  State<BankSampahApp> createState() => _BankSampahAppState();
}

class _BankSampahAppState extends State<BankSampahApp> {
  final auth = Supabase.instance.client.auth;
  late final events = auth.onAuthStateChange;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BankSampah SDG12',
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: StreamBuilder<AuthState>(
        stream: events,
        builder: (context, snapshot) {
          final user = snapshot.data?.session?.user ?? auth.currentSession?.user;
          if (user == null) return const AuthPage();
          return SetoranPage(key: ValueKey(user.id));
        },
      ),
    );
  }
}
