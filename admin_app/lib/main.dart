import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'config/app_config.dart';
import 'services/admin_api.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
    [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light));
  runApp(const AdminApp());
}

class AdminApp extends StatefulWidget {
  const AdminApp({super.key});
  @override State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  final _nav = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // Global 401 handler: token expired → back to login
    AdminApi.on401(() {
      _nav.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (r) => false);
    });
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: AppConfig.appName,
    debugShowCheckedModeBanner: false,
    theme: AppTheme.theme,
    navigatorKey: _nav,
    home: const _Splash(),
    builder: (ctx, child) => MediaQuery(
      data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.noScaling),
      child: child!),
  );
}

// Show login or dashboard depending on stored token
class _Splash extends StatefulWidget {
  const _Splash();
  @override State<_Splash> createState() => _SplashState();
}

class _SplashState extends State<_Splash> {
  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    print('Splash: Starting token check...'); // Added print statement
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    try {
      final loggedIn = await AdminApi.isLoggedIn();
      debugPrint('Splash: isLoggedIn=$loggedIn');
      if (!mounted) return;
      print('Splash: Navigating based on login status...'); // Added print statement
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => loggedIn ? const DashboardScreen() : const LoginScreen()));
    } catch (e) {
      debugPrint('Splash ERROR: $e');
      print('Splash: Error during check, navigating to LoginScreen.'); // Added print statement
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(
          builder: (_) => const LoginScreen()));
      }
    }
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: CircularProgressIndicator()));
}
