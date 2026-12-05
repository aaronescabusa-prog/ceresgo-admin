import 'package:flutter/material.dart';

import 'app.dart';
import 'core/storage/local_store.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await LocalStore.open();
  runApp(CeresGoApp(state: AppState(store)));
}
