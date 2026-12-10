import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/config/api_config.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/providers/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = TokenStorage();
  final apiClient = ApiClient(storage);
  final repository = AuthRepositoryImpl(
    remote: AuthRemoteDataSource(apiClient),
    storage: storage,
  );
  final controller = AuthController(repository);

  if (kIsWeb && ApiConfig.googleWebClientId.isNotEmpty) {
    await GoogleSignIn.instance.initialize(
      clientId: ApiConfig.googleWebClientId,
    );
  } else if (!kIsWeb && ApiConfig.googleServerClientId.isNotEmpty) {
    await GoogleSignIn.instance.initialize(
      serverClientId: ApiConfig.googleServerClientId,
    );
  }

  await initializeDateFormatting('id_ID');
  await controller.restoreSession();

  runApp(LaporFasApp(controller: controller, apiClient: apiClient));
}
