import 'package:material_ui/material_ui.dart';

import 'core/services/session_service.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/navigation/main_navigation_screen.dart';

class JewelCraftApp extends StatefulWidget {
  const JewelCraftApp({super.key});

  @override
  State<JewelCraftApp> createState() => _JewelCraftAppState();
}

class _JewelCraftAppState extends State<JewelCraftApp> {
  late final SessionService _sessionService;

  @override
  void initState() {
    super.initState();

    _sessionService = SessionService();
    _sessionService.checkSession();
  }

  @override
  void dispose() {
    _sessionService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JewelCraft',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: AnimatedBuilder(
        animation: _sessionService,
        builder: (context, child) {
          if (_sessionService.isCheckingSession) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFB8924B),
                ),
              ),
            );
          }

          if (_sessionService.isAuthenticated) {
            return MainNavigationScreen(
              sessionData: _sessionService.sessionData!,
              sessionService: _sessionService,
            );
          }

          return LoginScreen(sessionService: _sessionService);
        },
      ),
    );
  }
}