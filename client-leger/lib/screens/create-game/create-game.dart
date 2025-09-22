import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'game_item.dart';
import 'game_card.dart';

class CreateGame extends StatefulWidget {
  @override
  State<CreateGame> createState() => _CreateGameState();
}

class _CreateGameState extends State<CreateGame> {
  final String createGameTitle = 'Créer une nouvelle partie';
  final double titleFontSize = 35.0;
  final String fontFamily = 'Papyrus';

  String get baseUrl => dotenv.env['SERVER_URL'] ?? 'http://localhost:3000/';
  String _normalizeBase(String url) => url.endsWith('/') ? url : '$url/';

  bool _loading = true;
  String? _error;
  List<GameItem> _games = [];

  @override
  void initState() {
    super.initState();
    _fetchGames();
  }

  Future<void> _fetchGames() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final base = _normalizeBase(baseUrl);
      final uri = Uri.parse('${base}api/maps/visible');
      final res = await http.get(uri);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
        final games = data
            .map((e) => GameItem.fromJson(e as Map<String, dynamic>))
            .toList();
        setState(() {
          _games = games;
          _loading = false;
        });
      } else {
        throw Exception('HTTP ${res.statusCode}');
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur de chargement des parties';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/backgrounds/title_page_bgd13.jpg',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          createGameTitle,
                          style: TextStyle(
                            fontFamily: fontFamily,
                            color: Colors.white,
                            fontSize: titleFontSize,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Divider(color: Colors.white70),
                ),
                Expanded(child: _buildBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: TextStyle(
                color: Colors.white,
                fontFamily: fontFamily,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _fetchGames,
              child: Text(
                'Réessayer',
                style: TextStyle(fontFamily: fontFamily),
              ),
            ),
          ],
        ),
      );
    }
    if (_games.isEmpty) {
      return Center(
        child: Text(
          'Aucune partie disponible',
          style: TextStyle(
            color: Colors.white,
            fontFamily: fontFamily,
            fontSize: 18,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: GameCard.cardSize, // Use cardSize from GameCard
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: _games.length,
        itemBuilder: (context, index) {
          final game = _games[index];
          return GameCard(game: game, fontFamily: fontFamily);
        },
      ),
    );
  }
}
