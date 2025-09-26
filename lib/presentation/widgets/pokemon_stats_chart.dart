import 'package:flutter/material.dart';
import 'package:pokedex_clean_architecture/data/services/logging_service.dart';
import 'package:opentelemetry/api.dart';

class PokemonStatsChart extends StatelessWidget {
  final Map<String, int> stats;
  final Span parentSpan;

  const PokemonStatsChart({
    super.key,
    required this.stats,
    required this.parentSpan,
  });

  @override
  Widget build(BuildContext context) {
    // Log chart build
    LoggingService.log(
      'Building PokemonStatsChart UI',
      {'stats_count': stats.length},
      parentSpan: parentSpan,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: stats.entries.map((entry) {
        final statName = entry.key;
        final value = entry.value;

        // Optional: log individual stat entries
        LoggingService.log(
          'Rendering stat bar',
          {'stat_name': statName, 'value': value},
          parentSpan: parentSpan,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  statName.toUpperCase(),
                  textAlign: TextAlign.left,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  value.toString(),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: value / 150,
              backgroundColor: Colors.grey[300],
              color: Colors.redAccent,
              minHeight: 8,
            ),
            const SizedBox(height: 12),
          ],
        );
      }).toList(),
    );
  }
}
