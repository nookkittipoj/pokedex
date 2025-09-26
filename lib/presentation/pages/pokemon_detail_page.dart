import 'package:flutter/material.dart';
import '../../domain/entities/pokemon.dart';
import '../widgets/pokemon_main_info.dart';
import '../widgets/pokemon_stats_chart.dart';
import 'package:pokedex_clean_architecture/data/services/logging_service.dart';
import 'package:pokedex_clean_architecture/data/services/opentelemetry_service.dart';
import 'package:opentelemetry/api.dart';

class PokemonDetailPage extends StatefulWidget {
  final Pokemon pokemon;

  const PokemonDetailPage({super.key, required this.pokemon});

  @override
  State<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

class _PokemonDetailPageState extends State<PokemonDetailPage> {
  late Span _pageSpan;

  @override
  void initState() {
    super.initState();

    // Start parent span for the whole page
    _pageSpan = OpentelemetryService()
        .tracer
        .startSpan('pokemon_detail_page_${widget.pokemon.name}');

    LoggingService.log(
      'Pokemon Detail Page initState',
      {
        'pokemon_id': widget.pokemon.id,
        'pokemon_name': widget.pokemon.name,
        'types_count': widget.pokemon.types.length,
        'screen': 'PokemonDetailPage',
      },
      parentSpan: _pageSpan,
    );
  }

  @override
  void dispose() {
    LoggingService.log(
      'Pokemon Detail Page disposed',
      {
        'pokemon_id': widget.pokemon.id,
        'pokemon_name': widget.pokemon.name,
        'screen': 'PokemonDetailPage',
      },
      parentSpan: _pageSpan,
    );

    _pageSpan.end();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;

    LoggingService.log(
      'Building Pokemon Detail UI',
      {
        'pokemon_id': pokemon.id,
        'pokemon_name': pokemon.name,
        'screen': 'PokemonDetailPage',
      },
      parentSpan: _pageSpan,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '#${pokemon.id.toString().padLeft(3, '0')} ${pokemon.name[0].toUpperCase()}${pokemon.name.substring(1)}',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            PokemonMainInfo(
              pokemon: pokemon,
              parentSpan: _pageSpan,
            ),
            const SizedBox(height: 16),
            PokemonStatsChart(
              stats: pokemon.stats,
              parentSpan: _pageSpan,
            ),
          ],
        ),
      ),
    );
  }
}
