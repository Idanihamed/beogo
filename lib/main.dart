import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/services/storage_service.dart';
import 'app.dart';

void main() async {
  print('>>> Démarrage (main)');
  WidgetsFlutterBinding.ensureInitialized();
  print('>>> Binding Initialisé');

  // Initialize date formatting for French
  await initializeDateFormatting('fr_FR', null);
  print('>>> Date Formatting Initialisé (fr)');

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));

  // Initialize storage
  final storage = await StorageService.getInstance();
  print('>>> Storage Initialisé');

  runApp(BeogoApp(storageService: storage));
  print('>>> App Lancée');
}
