import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:opentelemetry/api.dart';
import 'package:opentelemetry/sdk.dart';

import 'package:pokedex_clean_architecture/data/interceptors/firebase_performance_interceptor.dart';
import 'package:pokedex_clean_architecture/data/services/opentelemetry_service.dart';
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
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await dotenv.load(fileName: '.env');

  cloudLogger = GoogleCloudLoggingService();
  await cloudLogger.init();

  await OpentelemetryService().init();

  // forward logs to Google Cloud for release mode
  Logger.addOutputListener((event) {
    if (kReleaseMode) {
      cloudLogger.writeLog(event.level, event.lines.join('\n'));
    }
  });

  runApp(const ProviderScope(child: MyApp()));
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
      navigatorObservers: [routeObserver],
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
