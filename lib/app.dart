import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/dashboard_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/shell/main_shell_screen.dart';
import 'providers/auth_provider.dart';

class AnugerahMobileApp extends StatelessWidget {
  final TokenStorage tokenStorage;
  final ApiClient apiClient;

  const AnugerahMobileApp({
    super.key,
    required this.tokenStorage,
    required this.apiClient,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<AuthRepository>(create: (_) => AuthRepository(apiClient)),
        Provider<DashboardRepository>(create: (_) => DashboardRepository(apiClient)),
        ChangeNotifierProvider<AuthProvider>(
          create: (ctx) => AuthProvider(
            authRepository: ctx.read<AuthRepository>(),
            apiClient: apiClient,
          )..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'Anugerah Computer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.watch<AuthProvider>().status;

    return switch (status) {
      AuthStatus.initializing => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      AuthStatus.authenticated => const MainShellScreen(),
      AuthStatus.unauthenticated => const LoginScreen(),
    };
  }
}

