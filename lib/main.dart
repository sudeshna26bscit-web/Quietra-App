import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/app_shell.dart';
import 'screens/welcome_screen.dart';
import 'state/noise_log_store.dart';
import 'theme/quietra_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const QuietraApp());
}

class QuietraApp extends StatefulWidget {
  const QuietraApp({
    super.key,
    this.store,
  });

  final NoiseLogStore? store;

  @override
  State<QuietraApp> createState() => _QuietraAppState();
}

class _QuietraAppState extends State<QuietraApp> {
  late final NoiseLogStore _store = widget.store ?? NoiseLogStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quietra',
      debugShowCheckedModeBanner: false,
      theme: QuietraTheme.light,
      home: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          if (!_store.hasCompletedOnboarding) {
            return WelcomeScreen(onGetStarted: _store.completeOnboarding);
          }
          return AppShell(store: _store);
        },
      ),
    );
  }
}
