import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/services/storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/account_provider.dart';
import 'providers/savings_provider.dart';
import 'providers/investment_provider.dart';
import 'providers/tontine_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/card_provider.dart';
import 'providers/bank_account_provider.dart';
import 'routes/app_router.dart';

import 'core/services/api_service.dart';

class BeogoApp extends StatefulWidget {
  final StorageService storageService;
  const BeogoApp({super.key, required this.storageService});

  @override
  State<BeogoApp> createState() => _BeogoAppState();
}

class _BeogoAppState extends State<BeogoApp> {
  late final AuthProvider _authProvider;
  late final ApiService _apiService;

  @override
  void initState() {
    super.initState();
    print('>>> BeogoApp initState appelé');
    _apiService = ApiService(widget.storageService);
    _authProvider = AuthProvider(_apiService);
    _authProvider.initialize(widget.storageService);
  }

  @override
  Widget build(BuildContext context) {
    print('>>> BeogoApp build appelé');
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => AccountProvider(_apiService)),
        ChangeNotifierProvider(create: (_) => SavingsProvider(_apiService)),
        ChangeNotifierProvider(create: (_) => InvestmentProvider(_apiService)),
        ChangeNotifierProvider(create: (_) => TontineProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider(_apiService)),
        ChangeNotifierProvider(create: (_) => CardProvider(_apiService)),
        ChangeNotifierProvider(create: (_) => BankAccountProvider(_apiService)),
        Provider<StorageService>.value(value: widget.storageService),
        Provider<ApiService>.value(value: _apiService),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final router = AppRouter.router(auth);
          return MaterialApp.router(
            title: 'BEOGO',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            routerConfig: router,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.noScaling),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
