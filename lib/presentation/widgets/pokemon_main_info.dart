import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/pokemon.dart';
import 'pokemon_type_badges.dart';
import 'package:pokedex_clean_architecture/data/services/logging_service.dart';
import 'package:opentelemetry/api.dart';

class PokemonMainInfo extends StatefulWidget {
  final Pokemon pokemon;
  final Span parentSpan;

  const PokemonMainInfo(
      {super.key, required this.pokemon, required this.parentSpan});

  @override
  State<PokemonMainInfo> createState() => _PokemonMainInfoState();
}

class _PokemonMainInfoState extends State<PokemonMainInfo>
    with SingleTickerProviderStateMixin {
  bool _showFront = true;
  bool _isShiny = false;
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _flipTimer;

  @override
  void initState() {
    super.initState();

    LoggingService.log(
      'PokemonMainInfo initState',
      {'pokemon_id': widget.pokemon.id},
      parentSpan: widget.parentSpan,
    );

    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _preloadImages();
    });

    _flipTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _flip();
    });

    _controller.value = 0;
  }

  Future<void> _preloadImages() async {
    final context = this.context;
    final urls = [
      widget.pokemon.frontDefaultUrl,
      widget.pokemon.backDefaultUrl,
      widget.pokemon.frontShinyUrl,
      widget.pokemon.backShinyUrl,
    ];

    for (var url in urls) {
      if (url.isNotEmpty) {
        try {
          await precacheImage(NetworkImage(url), context);
          LoggingService.log(
            'Preloaded Pokemon image',
            {'url': url, 'pokemon_id': widget.pokemon.id},
            parentSpan: widget.parentSpan,
          );
        } catch (e) {
          LoggingService.log(
            'Failed to preload Pokemon image',
            {
              'url': url,
              'pokemon_id': widget.pokemon.id,
              'error': e.toString()
            },
            parentSpan: widget.parentSpan,
          );
        }
      }
    }
  }

  void _flip() {
    if (_showFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    setState(() {
      _showFront = !_showFront;
    });

    LoggingService.log(
      'Flipped Pokemon image',
      {
        'pokemon_id': widget.pokemon.id,
        'showFront': _showFront,
        'isShiny': _isShiny
      },
      parentSpan: widget.parentSpan,
    );
  }

  void _toggleShiny() {
    setState(() {
      _isShiny = !_isShiny;
    });

    LoggingService.log(
      'Toggled Pokemon shiny',
      {'pokemon_id': widget.pokemon.id, 'isShiny': _isShiny},
      parentSpan: widget.parentSpan,
    );
  }

  Widget _buildImage() {
    String url;
    if (_showFront && !_isShiny)
      url = widget.pokemon.frontDefaultUrl;
    else if (_showFront && _isShiny)
      url = widget.pokemon.frontShinyUrl;
    else if (!_showFront && !_isShiny)
      url = widget.pokemon.backDefaultUrl;
    else
      url = widget.pokemon.backShinyUrl;

    return Image.network(
      url,
      key: ValueKey(url),
      height: 100,
      width: 100,
      fit: BoxFit.contain,
    );
  }

  @override
  void dispose() {
    _flipTimer?.cancel();
    _controller.dispose();

    LoggingService.log(
      'PokemonMainInfo disposed',
      {'pokemon_id': widget.pokemon.id},
      parentSpan: widget.parentSpan,
    );

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    LoggingService.log(
      'Building PokemonMainInfo UI',
      {'pokemon_id': widget.pokemon.id},
      parentSpan: widget.parentSpan,
    );

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Column(
              children: [
                Hero(
                  tag: 'pokemon-${widget.pokemon.id}',
                  child: GestureDetector(
                    onTap: _flip,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) {
                        final angle = _animation.value * 3.1415926535897932;
                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          alignment: Alignment.center,
                          child: angle <= 3.1415926535897932 / 2
                              ? _buildImage()
                              : Transform(
                                  transform: Matrix4.identity()
                                    ..rotateY(3.1415926535897932),
                                  alignment: Alignment.center,
                                  child: _buildImage(),
                                ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 150,
                  child: ElevatedButton(
                    onPressed: _toggleShiny,
                    child: Text(_isShiny ? 'Show Normal' : 'Show Shiny'),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.pokemon.name[0].toUpperCase() +
                        widget.pokemon.name.substring(1),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  PokemonTypeBadges(types: widget.pokemon.types),
                  const SizedBox(height: 8),
                  Text('Height: ${widget.pokemon.height}'),
                  Text('Weight: ${widget.pokemon.weight}'),
                  Text('Abilities: ${widget.pokemon.abilities.join(', ')}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
