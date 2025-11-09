import 'dart:async';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:flutter/material.dart';

class RankingsPage extends StatefulWidget {
  const RankingsPage({super.key});

  @override
  State<RankingsPage> createState() => _RankingsPageState();
}

class _RankingsPageState extends State<RankingsPage> {
  List<_LeaderboardUser> _users = const [];
  bool _loading = true;
  String? _error;

  void Function(dynamic)? _onUsers;
  void Function(dynamic)? _onStats;
  void Function(dynamic)? _onError;
  void Function(dynamic)? _onConnect;

  bool _requestedStats = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _error = null;
      _requestedStats = false;
    });

    try {
      await SocketService.I.connect();

      _onUsers = (data) {
        try {
          final users = _parseUsers(data);
          setState(() {
            _users = users;
          });
          if (!_requestedStats) {
            _requestedStats = true;
            SocketService.I.emit('getAllUserStatistics');
          }
        } catch (e) {
          setState(() {
            _error = 'Erreur de lecture des utilisateurs';
            _loading = false;
          });
        }
      };
      SocketService.I.on('everyUser', _onUsers!);

      _onStats = (data) {
        try {
          final statsList = _parseStats(data);
          final byUid = {for (final s in statsList) s.uid: s};
          setState(() {
            _users = _users.map((u) {
              final s = byUid[u.uid];
              if (s == null) return u.copyWithComputed(null);
              return u.copyWithComputed(s);
            }).toList();

            _users.sort(
              (a, b) =>
                  (b.lifetimeEarnings ?? 0).compareTo(a.lifetimeEarnings ?? 0),
            );

            for (int i = 0; i < _users.length; i++) {
              _users[i] = _users[i].copyWith(rank: i + 1);
            }

            _loading = false;
            _error = null;
          });
        } catch (e) {
          setState(() {
            _loading = false;
            _error = 'Erreur de lecture des statistiques';
          });
        }
      };
      SocketService.I.on('AllUserStatistics', _onStats!);

      _onError = (data) {
        final msg = data?.toString().toLowerCase() ?? '';
        if (msg.contains('auth') || msg.contains('utilisateur')) {
          Future.delayed(const Duration(milliseconds: 200), () {
            if (_users.isEmpty) {
              SocketService.I.emit('getEveryUser');
            } else {
              SocketService.I.emit('getAllUserStatistics');
            }
          });
        }
      };
      SocketService.I.on('errorMessage', _onError!);

      _onConnect = (_) {
        SocketService.I.emit('getEveryUser');
      };
      SocketService.I.on('connect', _onConnect!);

      Future.delayed(const Duration(milliseconds: 50), () {
        SocketService.I.emit('getEveryUser');
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Erreur de connexion au serveur: $e';
      });
    }
  }

  @override
  void dispose() {
    if (_onUsers != null) {
      SocketService.I.offWithHandler('everyUser', _onUsers!);
    }
    if (_onStats != null) {
      SocketService.I.offWithHandler('AllUserStatistics', _onStats!);
    }
    if (_onError != null) {
      SocketService.I.offWithHandler('errorMessage', _onError!);
    }
    if (_onConnect != null) {
      SocketService.I.offWithHandler('connect', _onConnect!);
    }
    super.dispose();
  }

  List<_LeaderboardUser> _parseUsers(dynamic data) {
    final list = <Map<String, dynamic>>[];
    if (data is List) {
      for (final e in data) {
        if (e is Map) list.add(Map<String, dynamic>.from(e));
      }
    } else if (data is Map) {
      for (final v in data.values) {
        if (v is Map) list.add(Map<String, dynamic>.from(v));
      }
    }
    return list.map(_LeaderboardUser.fromJson).toList();
  }

  List<_UserStats> _parseStats(dynamic data) {
    final list = <Map<String, dynamic>>[];
    if (data is List) {
      for (final e in data) {
        if (e is Map) list.add(Map<String, dynamic>.from(e));
      }
    } else if (data is Map) {
      if (data.containsKey('uid')) {
        list.add(Map<String, dynamic>.from(data));
      } else {
        for (final v in data.values) {
          if (v is Map) list.add(Map<String, dynamic>.from(v));
        }
      }
    }
    return list.map(_UserStats.fromJson).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ThemedBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppHeader(
                title: 'Classements',
                showRankings: false,
                onBack: () => Navigator.of(context).maybePop(),
                onTapShop: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const ShopPage()),
                  );
                },
                onTapSettings: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
                onTapLogout: () => performLogoutFlow(context),
              ),
              const Divider(color: Colors.white, height: 16, thickness: 1),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white70),
                      )
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : _buildLeaderboardList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaderboardList() {
    if (_users.isEmpty) {
      return const Center(
        child: Text(
          'Aucun utilisateur',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    // Header + rows
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
          child: Row(
            children: const [
              _Cell(text: 'Rang', flex: 1, bold: true),
              _Cell(text: 'Nom d\'utilisateur', flex: 4, bold: true),
              _Cell(text: 'Gains à vie', flex: 3, bold: true),
              _Cell(text: 'Parties jouées', flex: 2, bold: true),
              _Cell(text: 'Victoires', flex: 2, bold: true),
              _Cell(text: 'Taux de victoire', flex: 3, bold: true),
              _Cell(text: 'Durée totale de jeu', flex: 3, bold: true),
            ],
          ),
        ),
        const Divider(color: Colors.white24, height: 1),
        Expanded(
          child: ListView.separated(
            itemCount: _users.length,
            separatorBuilder: (_, __) =>
                const Divider(color: Colors.white12, height: 1),
            itemBuilder: (context, index) {
              final u = _users[index];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    _Cell(text: '${u.rank ?? index + 1}', flex: 1),
                    _Cell(text: u.displayName, flex: 4),
                    _Cell(text: (u.lifetimeEarnings ?? 0).toString(), flex: 3),
                    _Cell(text: '${u.totalGamesPlayed}', flex: 2),
                    _Cell(text: '${u.wins}', flex: 2),
                    _Cell(text: '${u.winRate.toStringAsFixed(2)}%', flex: 3),
                    _Cell(
                      text: _formatDuration(u.totalGameDurationSeconds),
                      flex: 3,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDuration(int seconds) {
    if (seconds <= 0) return '00:00:00';
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(h)}:${two(m)}:${two(s)}';
  }
}

class _LeaderboardUser {
  final String uid;
  final String? username;
  final String? email;
  final int? lifetimeEarnings;

  final int? rank;
  final int totalGamesPlayed;
  final int wins;
  final double winRate; // 0..100
  final int totalGameDurationSeconds;

  const _LeaderboardUser({
    required this.uid,
    this.username,
    this.email,
    this.lifetimeEarnings,
    this.rank,
    this.totalGamesPlayed = 0,
    this.wins = 0,
    this.winRate = 0.0,
    this.totalGameDurationSeconds = 0,
  });

  String get displayName => (username?.trim().isNotEmpty == true)
      ? username!.trim()
      : (email?.trim().isNotEmpty == true ? email!.trim() : uid);

  _LeaderboardUser copyWith({
    String? uid,
    String? username,
    String? email,
    int? lifetimeEarnings,
    int? rank,
    int? totalGamesPlayed,
    int? wins,
    double? winRate,
    int? totalGameDurationSeconds,
  }) => _LeaderboardUser(
    uid: uid ?? this.uid,
    username: username ?? this.username,
    email: email ?? this.email,
    lifetimeEarnings: lifetimeEarnings ?? this.lifetimeEarnings,
    rank: rank ?? this.rank,
    totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
    wins: wins ?? this.wins,
    winRate: winRate ?? this.winRate,
    totalGameDurationSeconds:
        totalGameDurationSeconds ?? this.totalGameDurationSeconds,
  );

  _LeaderboardUser copyWithComputed(_UserStats? s) {
    if (s == null) {
      return copyWith(
        totalGamesPlayed: 0,
        wins: 0,
        winRate: 0,
        totalGameDurationSeconds: 0,
      );
    }
    final totalGames = (s.numOfClassicPartiesPlayed + s.numOfCTFPartiesPlayed);
    final wins = s.numOfPartiesWon;
    final winRate = totalGames > 0 ? (wins / totalGames) * 100.0 : 0.0;
    final totalSeconds = s.gameDurationsForPlayer
        .fold<double>(0.0, (a, b) => a + b)
        .round();
    return copyWith(
      totalGamesPlayed: totalGames,
      wins: wins,
      winRate: double.parse(winRate.toStringAsFixed(2)),
      totalGameDurationSeconds: totalSeconds,
    );
  }

  factory _LeaderboardUser.fromJson(Map<String, dynamic> j) {
    String id = (j['uid'] ?? '').toString();
    String? username = (j['username'] as String?);
    String? email = (j['email'] as String?);
    int? earnings;
    final rawEarn = j['lifetimeEarnings'];
    if (rawEarn is num) earnings = rawEarn.toInt();
    if (rawEarn is String) earnings = int.tryParse(rawEarn);

    return _LeaderboardUser(
      uid: id,
      username: username,
      email: email,
      lifetimeEarnings: earnings,
    );
  }
}

class _UserStats {
  final String uid;
  final int numOfClassicPartiesPlayed;
  final int numOfCTFPartiesPlayed;
  final int numOfPartiesWon;
  final List<double> gameDurationsForPlayer;

  const _UserStats({
    required this.uid,
    required this.numOfClassicPartiesPlayed,
    required this.numOfCTFPartiesPlayed,
    required this.numOfPartiesWon,
    required this.gameDurationsForPlayer,
  });

  factory _UserStats.fromJson(Map<String, dynamic> j) => _UserStats(
    uid: (j['uid'] ?? '').toString(),
    numOfClassicPartiesPlayed: ((j['numOfClassicPartiesPlayed'] as num?) ?? 0)
        .toInt(),
    numOfCTFPartiesPlayed: ((j['numOfCTFPartiesPlayed'] as num?) ?? 0).toInt(),
    numOfPartiesWon: ((j['numOfPartiesWon'] as num?) ?? 0).toInt(),
    gameDurationsForPlayer: ((j['gameDurationsForPlayer'] as List?) ?? const [])
        .map<double>((e) {
          if (e is num) return e.toDouble();
          if (e is String) return double.tryParse(e) ?? 0.0;
          return 0.0;
        })
        .toList(),
  );
}

class _Cell extends StatelessWidget {
  final String text;
  final int flex;
  final bool bold;

  const _Cell({required this.text, this.flex = 1, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
