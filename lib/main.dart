import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Unhandled PlatformError: $error\n$stack');
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFFF8FAFC),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.error_outline, size: 42, color: Color(0xFFE11D48)),
              SizedBox(height: 12),
              Text(
                'Terjadi gangguan tampilan. Silakan muat ulang halaman.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF334155)),
              ),
            ],
          ),
        ),
      ),
    );
  };

  try {
    await initializeDateFormatting('id_ID');
  } catch (e) {
    debugPrint('Gagal memuat locale id_ID: $e');
  }

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage: tokenStorage);

  runApp(
    AnugerahMobileApp(
      tokenStorage: tokenStorage,
      apiClient: apiClient,
    ),
  );
}
