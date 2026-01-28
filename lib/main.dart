import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'features/dashboard/data/datasources/market_remote_datasource.dart';
import 'features/dashboard/data/repositories/market_repository_impl.dart';
import 'features/dashboard/domain/usecases/get_market_data.dart';
import 'features/dashboard/presentation/providers/market_provider.dart';
import 'features/dashboard/presentation/pages/main_navigation.dart';

import 'core/services/notification_service.dart';
import 'core/services/tracked_coins_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();

  final prefs = await SharedPreferences.getInstance();

  runApp(ArbitrageHunterApp(prefs: prefs));
}

class ArbitrageHunterApp extends StatelessWidget {
  final SharedPreferences prefs;

  const ArbitrageHunterApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    final client = http.Client();
    final remoteDataSource = MarketRemoteDataSourceImpl(client: client);
    final repository = MarketRepositoryImpl(remoteDataSource: remoteDataSource);
    final getMarketData = GetMarketData(repository);
    final trackedCoinsService = TrackedCoinsService(prefs);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => MarketProvider(
            getMarketData: getMarketData,
            trackedCoinsService: trackedCoinsService,
          ),
        ),
      ],
      child: Consumer<MarketProvider>(
        builder: (context, provider, _) {
          return MaterialApp(
            title: 'Arbitrage Hunter',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blueGrey,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
              textTheme: GoogleFonts.kanitTextTheme(),
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blueGrey,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
              textTheme: GoogleFonts.kanitTextTheme(ThemeData.dark().textTheme),
            ),
            themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const MainNavigation(),
          );
        },
      ),
    );
  }
}
