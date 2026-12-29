import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/app_shell.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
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
    this.showSplash = true,
  });

  final NoiseLogStore? store;
  final bool showSplash;

  @override
  State<QuietraApp> createState() => _QuietraAppState();
}

class _QuietraAppState extends State<QuietraApp> {
  late final NoiseLogStore _store = widget.store ?? NoiseLogStore();
  late bool _showingSplash = widget.showSplash;

  void _finishSplash() {
    if (!mounted) return;
    setState(() => _showingSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quietra',
      debugShowCheckedModeBanner: false,
      theme: QuietraTheme.light,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          return FadeTransition(opacity: animation, child: child);
        },
        child: _showingSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                onFinished: _finishSplash,
              )
            : ListenableBuilder(
                key: const ValueKey('app'),
                listenable: _store,
                builder: (context, _) {
                  if (!_store.hasCompletedOnboarding) {
                    return WelcomeScreen(
                      onGetStarted: _store.completeOnboarding,
                    );
                  }
                  if (!_store.isAuthenticated) {
                    if (_store.showRegisterScreen) {
                      return RegisterScreen(
                        onBack: _store.openLoginScreen,
                        onRegistered: ({
                          required String fullName,
                          required String email,
                          required String phone,
                        }) {
                          _store.signInResident(
                            fullName: fullName,
                            email: email,
                            phone: phone,
                          );
                        },
                      );
                    }
                    return LoginScreen(
                      authService: _store.authService,
                      onBack: _store.reopenOnboarding,
                      onOpenRegister: _store.openRegisterScreen,
                      onAuthenticated: ({
                        required String fullName,
                        required String email,
                        required String phone,
                      }) {
                        _store.signInResident(
                          fullName: fullName,
                          email: email,
                          phone: phone,
                        );
                      },
                    );
                  }
                  return AppShell(store: _store);
                },
              ),
      ),
    );
  }
}
