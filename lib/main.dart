import 'dart:convert';
import 'dart:io';
import 'package:faro/faro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

import 'package:pokedex_clean_architecture/data/interceptors/firebase_performance_interceptor.dart';
import 'package:pokedex_clean_architecture/firebase_options.dart';

import 'data/datasources/pokemon_remote_data_source.dart';
import 'data/interceptors/global_loading_interceptor.dart';
import 'data/repositories/pokemon_repository_impl.dart';
import 'domain/usecases/get_pokemon_list.dart';
import 'domain/usecases/get_pokemon_detail.dart';
import 'presentation/pages/pokemon_list_page.dart';

import 'data/services/google_cloud_logging_service.dart';

final logger = Logger();
late GoogleCloudLoggingService cloudLogger;

Future<void> main() async {
  print("🚀 Starting app initialization...");

  WidgetsFlutterBinding.ensureInitialized();
  print("✅ WidgetsFlutterBinding initialized");

  print("🔥 Initializing Firebase...");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  print("✅ Firebase initialized");

  print("🔧 Loading environment variables...");
  await dotenv.load(fileName: '.env');
  print("✅ Environment variables loaded");

  print("☁️ Initializing Google Cloud Logger...");
  cloudLogger = GoogleCloudLoggingService();
  await cloudLogger.init();
  print("✅ Google Cloud Logger initialized");

  // forward logs to Google Cloud for release mode
  Logger.addOutputListener((event) {
    if (kReleaseMode) {
      cloudLogger.writeLog(event.level, event.lines.join('\n'));
    }
  });

  print("✅ Logger output listener configured");

  print("🌐 Setting up HTTP overrides...");
  HttpOverrides.global = FaroHttpOverrides(HttpOverrides.current);
  print("✅ HTTP overrides configured");

  print("📊 Starting Faro initialization...");

  Faro().runApp(
    optionsConfiguration: FaroConfig(
      appName: "pokedex",
      appVersion: "1.0.0",
      appEnv: "production",
      apiKey: "71ABE3A2-449D-4824-8967-EE984CEBEE2E",
      collectorUrl: "https://2cbb749f6281.ngrok-free.app/collect",
      collectorHeaders: {
        "Content-Type": "application/json",
      },
    ),
    appRunner: () {
      print("🎯 Starting Flutter app...");
      runApp(ProviderScope(
          child: DefaultAssetBundle(
              bundle: FaroAssetBundle(),
              child: const FaroUserInteractionWidget(child: MyApp()))));
      print("✅ Flutter app started successfully");
    },
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dio = Dio()
      ..interceptors.add(FirebasePerformanceInterceptor())
      ..interceptors.add(GlobalLoadingInterceptor(ref));

    final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();
    final remoteDataSource = PokemonRemoteDataSourceImpl(dio);
    final repository = PokemonRepositoryImpl(remoteDataSource);

    final getPokemonList = GetPokemonList(repository);
    final getPokemonDetail = GetPokemonDetail(repository);

    return MaterialApp(
      navigatorObservers: [routeObserver, FaroNavigationObserver()],
      debugShowCheckedModeBanner: false,
      title: 'Pokedex',
      theme: ThemeData(useMaterial3: true),
      home: PokemonListPage(
        getPokemonList: getPokemonList,
        getPokemonDetail: getPokemonDetail,
      ),
    );
  }
}
