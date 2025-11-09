import 'dart:async';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/models/leaderboard_user.dart';
import 'package:client_leger/widgets/leaderboard/leaderboard_cell.dart';
import 'package:client_leger/utils/theme/theme_config.dart';
import 'package:flutter/material.dart';

class RankingsPage extends StatefulWidget {
  const RankingsPage({super.key});

  @override
  State<RankingsPage> createState() => _RankingsPageState();
}

class _RankingsPageState extends State<RankingsPage> {
  List<LeaderboardUser> _users = const [];
  bool _loading = true;
  String? _error;

  void Function(dynamic)? _onUsers;
  void Function(dynamic)? _onStats;
  void Function(dynamic)? _onError;
  void Function(dynamic)? _onConnect;

  bool _requestedStats = false;
  String _sortColumn = 'lifetimeEarnings';
  bool _sortAsc = false; // default desc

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

            _sortUsers();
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

  void _sortUsers([String? column]) {
    if (column != null) {
      if (_sortColumn == column) {
        _sortAsc = !_sortAsc;
      } else {
        _sortColumn = column;
        _sortAsc = false;
      }
    }

    int dir = _sortAsc ? 1 : -1; // asc: 1, desc: -1
    _users.sort((a, b) {
      num av;
      num bv;
      switch (_sortColumn) {
        case 'lifetimeEarnings':
          av = (a.lifetimeEarnings ?? 0);
          bv = (b.lifetimeEarnings ?? 0);
          break;
        case 'gamesPlayed':
          av = a.totalGamesPlayed;
          bv = b.totalGamesPlayed;
          break;
        case 'wins':
          av = a.wins;
          bv = b.wins;
          break;
        case 'winRate':
          av = a.winRate;
          bv = b.winRate;
          break;
        case 'duration':
          av = a.totalGameDurationSeconds;
          bv = b.totalGameDurationSeconds;
          break;
        case 'username':
          final an = a.displayName.toLowerCase();
          final bn = b.displayName.toLowerCase();
          return dir * an.compareTo(bn);
        default:
          av = 0;
          bv = 0;
      }
      if (av == bv) return 0;
      return dir * (av.compareTo(bv));
    });

    for (int i = 0; i < _users.length; i++) {
      _users[i] = _users[i].copyWith(rank: i + 1);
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

  List<LeaderboardUser> _parseUsers(dynamic data) {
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
    return list.map(LeaderboardUser.fromJson).toList();
  }

  List<UserStats> _parseStats(dynamic data) {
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
    return list.map(UserStats.fromJson).toList();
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
            children: [
              const LeaderboardCell(
                text: 'Rang',
                flex: 1,
                bold: true,
                header: true,
              ),
              LeaderboardCell(
                text: 'Nom d\'utilisateur',
                flex: 4,
                bold: true,
                header: true,
                sorted: _sortColumn == 'username',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('username')),
              ),
              LeaderboardCell(
                text: 'Gains à vie',
                flex: 3,
                bold: true,
                header: true,
                sorted: _sortColumn == 'lifetimeEarnings',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('lifetimeEarnings')),
              ),
              LeaderboardCell(
                text: 'Parties jouées',
                flex: 2,
                bold: true,
                header: true,
                sorted: _sortColumn == 'gamesPlayed',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('gamesPlayed')),
              ),
              LeaderboardCell(
                text: 'Victoires',
                flex: 2,
                bold: true,
                header: true,
                sorted: _sortColumn == 'wins',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('wins')),
              ),
              LeaderboardCell(
                text: 'Taux de victoire',
                flex: 3,
                bold: true,
                header: true,
                sorted: _sortColumn == 'winRate',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('winRate')),
              ),
              LeaderboardCell(
                text: 'Durée totale de jeu',
                flex: 3,
                bold: true,
                header: true,
                sorted: _sortColumn == 'duration',
                ascending: _sortAsc,
                onTap: () => setState(() => _sortUsers('duration')),
              ),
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
                    LeaderboardCell(text: '${u.rank ?? index + 1}', flex: 1),
                    LeaderboardCell(text: u.displayName, flex: 4),
                    LeaderboardCell(
                      text: '\$${u.lifetimeEarnings ?? 0}',
                      flex: 3,
                      usePrimaryColor: true,
                    ),
                    LeaderboardCell(text: '${u.totalGamesPlayed}', flex: 2),
                    LeaderboardCell(text: '${u.wins}', flex: 2),
                    LeaderboardCell(
                      text: '${u.winRate.toStringAsFixed(2)}%',
                      flex: 3,
                      below: _buildWinRateBar(u.winRate),
                    ),
                    LeaderboardCell(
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

  Widget _buildWinRateBar(double winRate) {
    final pct = (winRate.clamp(0, 100)) / 100.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final filled = width * pct;
        return ValueListenableBuilder<ThemePalette>(
          valueListenable: ThemeConfig.palette,
          builder: (context, palette, _) {
            return Container(
              height: 6,
              decoration: BoxDecoration(
                color: palette.secondaryDark.withOpacity(0.4),
                borderRadius: BorderRadius.circular(3),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: filled,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [palette.primaryLight, palette.primary],
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
