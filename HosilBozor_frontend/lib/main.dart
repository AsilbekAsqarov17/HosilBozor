import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/api.dart';
import 'data/app_state.dart';
import 'data/store.dart';

const _address = String.fromEnvironment('HOSIL_API', defaultValue: 'http://localhost:8080');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final address = Uri.parse(_address);
  if (kReleaseMode && address.scheme != 'https') {
    throw StateError('Build with --dart-define=HOSIL_API=https://... so that sign-in is encrypted.');
  }
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(['Inter'], await rootBundle.loadString('assets/fonts/OFL.txt'));
  });
  const store = SecureStore();
  final state = AppState(Api(address: address, client: http.Client(), store: store), store);
  await state.restore(WidgetsBinding.instance.platformDispatcher.locale.languageCode);
  runApp(HosilApp(state));
}
