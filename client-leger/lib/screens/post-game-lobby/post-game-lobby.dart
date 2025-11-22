import 'dart:async';

import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/challenge/challenge_service.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/services/user-account/user-account.dart';
import 'package:client_leger/utils/theme/theme_config.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/models/global_stat.dart';
import 'package:client_leger/models/post_game_attribute.dart';
import 'package:client_leger/widgets/post-game/single_global_stat.dart';
import 'package:client_leger/widgets/post-game/post_game_attribute_header.dart';
import 'package:client_leger/widgets/post-game/grouped_post_game_attribute_header.dart';
import 'package:client_leger/widgets/post-game/player_statistics.dart';
import 'package:client_leger/services/singleton/service-locator.dart';
import 'package:flutter/foundation.dart';
import 'package:client_leger/widgets/theme/themed_background.dart';
import 'package:easy_localization/easy_localization.dart';

class PostGameLobby extends StatefulWidget {
  final VoidCallback? onQuit;
  final List<PostGameAttribute> postGameAttributes;
  final dynamic gameRoomService;

  const PostGameLobby({
    Key? key,
    this.onQuit,
    this.postGameAttributes = const [],
    required this.gameRoomService,
  }) : super(key: key);

  @override
  State<PostGameLobby> createState() => _PostGameLobbyState();
}

class _PostGameLobbyState extends State<PostGameLobby> {
  StreamSubscription? _listAllPlayersSub;
  String? currentPlayerId;
  SocketService? socket;

  bool showBalanceBreakdown = false;
  String selectedAttribute = '';
  Map<String, SortOrder> sortOrders = {};
  List<Player> sortedPlayers = [];
  List<Player> allPlayers = [];

  Map<String, dynamic>? currentRoom;
  int totalTerrainTiles = 0;
  int totalDoors = 0;

  List<GlobalStat> globalStats = [];
  String doorsInteractedPercentage = "0%";
  double globalTilesVisitedPercentage = 0.0;
  int nbFlagBearers = 0;
  String gameDuration = "00:00";
  int turns = 0;
  late final UserAccountService _userAccountService;

  int? _cachedBalanceVariation;
  bool _balanceAdjusted = false;

  @override
  void initState() {
    super.initState();
    socket = SocketService.I;
    socket?.connect();
    this.currentPlayerId = socket?.id ?? "";
    _userAccountService = ServiceLocator.userAccount;
    _bindToGameRoomService();
  }

  @override
  void dispose() {
    _listAllPlayersSub?.cancel();
    super.dispose();
  }

  void _bindToGameRoomService() {
    if (widget.gameRoomService.currentRoom != null) {
      setState(() {
        currentRoom = widget.gameRoomService.currentRoom;
        _computeTotalTerrainTiles();
        _computeTotalDoors();
        _computeGlobalStats();
      });
    }

    widget.gameRoomService.room$.listen((room) {
      if (mounted && room != null) {
        setState(() {
          currentRoom = room;
          _computeTotalTerrainTiles();
          _computeTotalDoors();
          _computeGlobalStats();
        });
      }
    });

    _listAllPlayersSub = widget.gameRoomService.listPlayers$.listen((
      listAllPlayers,
    ) {
      if (mounted) {
        setState(() {
          allPlayers = listAllPlayers;

          _calculatePlayerStats();
          _computeGlobalStats();

          if (sortOrders.isEmpty) {
            sortedPlayers = List.from(allPlayers);
          } else {
            final currentAttribute = sortOrders.keys.first;
            final currentOrder = sortOrders[currentAttribute]!;
            _sortPlayers(currentAttribute, currentOrder);
          }

          if (!_balanceAdjusted && allPlayers.isNotEmpty && currentPlayerId != null) {
            _adjustBalanceOnce();
          }
        });
      }
    });
  }

  void _adjustBalanceOnce() {
    try {
      final variation = _computeBalanceVariation();
      if (variation != null) {
        _cachedBalanceVariation = variation;
        _userAccountService.adjustBalance(variation, addToLifetimeEarnings: true);
        _balanceAdjusted = true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error adjusting balance: $e');
      }
    }
  }

  void _computeGlobalStats() {
    if (currentRoom == null) return;

    final globalPostGameStats = currentRoom!["globalPostGameStats"];
    if (globalPostGameStats != null && globalPostGameStats is Map) {
      gameDuration = globalPostGameStats["gameDuration"] ?? "00:00";
      turns = globalPostGameStats["turns"] ?? 0;

      final globalTilesVisited = globalPostGameStats["globalTilesVisited"];
      if (globalTilesVisited != null && globalTilesVisited is List) {
        final uniqueTiles = <String>{};
        for (var pos in globalTilesVisited) {
          if (pos is Map) {
            final x = pos['x'];
            final y = pos['y'];
            if (x != null && y != null) {
              uniqueTiles.add('$x,$y');
            }
          }
        }

        globalTilesVisitedPercentage = _calculateInteractionPercentage(
          uniqueTiles.length,
          totalTerrainTiles,
        );
      }

      final doorsInteracted = globalPostGameStats["doorsInteracted"];
      if (doorsInteracted != null && doorsInteracted is List) {
        final uniqueDoors = <String>{};
        for (var pos in doorsInteracted) {
          if (pos is Map) {
            final x = pos['x'];
            final y = pos['y'];
            if (x != null && y != null) {
              uniqueDoors.add('$x,$y');
            }
          }
        }

        final percentage = _calculateInteractionPercentage(
          uniqueDoors.length,
          totalDoors,
        );
        if (percentage == -1.0) {
          doorsInteractedPercentage = "NA";
        } else {
          doorsInteractedPercentage = "${percentage.toStringAsFixed(2)}%";
        }
      }

      final isFlagMode = _isFlagMode();
      if (isFlagMode) {
        _calculateFlagBearers();
      }
    }

    _buildGlobalStatsList();
  }

  void _buildGlobalStatsList() {
    globalStats = [
      GlobalStat(
        id: 'game-duration',
        key: 'gameDuration',
        displayText: 'POST_GAME_LOBBY.STATS.GAME_LENGTH'.tr(),
        value: gameDuration,
      ),
      GlobalStat(id: 'turns', key: 'turns', displayText: 'POST_GAME_LOBBY.STATS.TURNS'.tr(), value: turns),
      GlobalStat(
        id: 'global-tiles-visited',
        key: 'globalTilesVisited',
        displayText: 'POST_GAME_LOBBY.STATS.GLOBAL_TILES_VISITED'.tr(),
        value: globalTilesVisitedPercentage >= 0
            ? '${globalTilesVisitedPercentage.toStringAsFixed(2)}%'
            : 'NA',
      ),
      GlobalStat(
        id: 'doors-interacted',
        key: 'doorsInteracted',
        displayText: 'POST_GAME_LOBBY.STATS.PCT_DOORS_INTEREACTED'.tr(),
        value: doorsInteractedPercentage,
      ),
    ];

    if (_isFlagMode()) {
      globalStats.add(
        GlobalStat(
          id: 'flag-bearers',
          key: 'nbFlagBearers',
          displayText: 'POST_GAME_LOBBY.STATS.NB_FLAG_BEARERS'.tr(),
          value: nbFlagBearers,
        ),
      );
    }
  }

  bool _isFlagMode() {
    if (currentRoom == null) return false;

    try {
      final gameMap = currentRoom!["gameMap"];
      if (gameMap != null && gameMap is Map) {
        final mode = gameMap["mode"];
        return mode == "GAME.MODE.CTF";
      }
    } catch (e) {
      print('Error checking flag mode: $e');
    }

    return false;
  }

  void _calculateFlagBearers() {
    nbFlagBearers = 0;

    for (var player in allPlayers) {
      if (player.collectedItems != null) {
        final flagCount = player.collectedItems!.where((itemId) {
          return itemId.toString().toLowerCase() == 'flag' ||
              itemId.toString() == '21';
        }).length;

        nbFlagBearers += flagCount;
      }
    }
  }

  bool isWinner(String id) {
    try {
      final player = allPlayers.firstWhere(
        (player) => player.id == id,
        orElse: () => throw Exception('Player not found'),
      );
      if (_isFlagMode()) {
        return player.inventory.any((item) => item["id"] == 21);
      }
      return player.postGameStats.victories == 3;
    } catch (e) {
      if (kDebugMode) {
        print('Error in isWinner for id $id: $e');
      }
      return false;
    }
  }

  int getChallengePrize(String id){
    try {
      final player = allPlayers.firstWhere(
        (player) => player.id == id,
        orElse: () => throw Exception('Player not found'),
      );
      return ChallengeService.isChallengeSuccess(player) 
          ? (player.assignedChallenge?.reward ?? 0) 
          : 0;
    } catch (e) {
      if (kDebugMode) {
        print('Error in getChallengePrize for id $id: $e');
      }
      return 0;
    }
  }

  int? _computeBalanceVariation() {
    if (currentPlayerId == null || allPlayers.isEmpty) {
      return null;
    }

    try {
      final playerId = currentPlayerId!;
      final isCurrentPlayerWinner = isWinner(playerId);
      final basePrize = isCurrentPlayerWinner ? 100 : 20;
      final poolShare = calculatePoolShare(isCurrentPlayerWinner);
      final challengePrize = getChallengePrize(playerId);

      return basePrize + poolShare + challengePrize;
    } catch (e) {
      if (kDebugMode) {
        print('Error computing balance variation: $e');
      }
      return null;
    }
  }



  int calculatePoolShare(bool isWinner) {
    final entryFee = currentRoom?["entryFee"] ?? 0;
    final nbPlayers = allPlayers.length;
    final totalPrizePool = entryFee * nbPlayers;

    if (totalPrizePool <= 0) {
      return 0;
    }

    if (isWinner) {
      return (totalPrizePool * 2 ~/ 3);
    }

    final nbLosers = nbPlayers - 1;
    return nbLosers > 0 ? (totalPrizePool ~/ 3 ~/ nbLosers) : 0;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemePalette>(
      valueListenable: ThemeConfig.palette,
      builder: (context, palette, _) {
        return Scaffold(
          body: ThemedBackground(
            child: Column(
              children: [
                AppHeader(
                  title: _isFlagMode()
                      ? "${'POST_GAME_LOBBY.TITLE'.tr()}: ${'POST_GAME_LOBBY.CTF'.tr()}"
                      : "${'POST_GAME_LOBBY.TITLE'.tr()}: ${'POST_GAME_LOBBY.CLASSIC'.tr()}",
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
                Expanded(
                  child: Row(
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.25,
                        child: Column(
                          children: [
                            SizedBox(height: 32),
                            _buildBalanceVariation(palette),
                            SizedBox(height: 20),
                            _buildGlobalStats(palette),
                            Spacer(),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            _buildAttributesHeader(),
                            Expanded(
                              child: sortedPlayers.isEmpty
                                  ? Center(
                                      child: CircularProgressIndicator(
                                        color: palette.primary,
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: sortedPlayers.length,
                                      itemBuilder: (context, index) {
                                        final playerId = sortedPlayers[index].id;

                                        return PlayerStatistics(
                                          allPlayers: allPlayers,
                                          player: sortedPlayers[index],
                                          selectedAttribute: selectedAttribute,
                                          isCurrentPlayer:
                                              sortedPlayers[index].id ==
                                              currentPlayerId,
                                          isWinner: isWinner(playerId),
                                          postGameAttributes:
                                              widget.postGameAttributes,
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                _buildBottomContainer(palette),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBalanceVariation(ThemePalette palette) {
    final variationText = _cachedBalanceVariation != null 
        ? "${'POST_GAME_LOBBY.REWARD'.tr()}: $_cachedBalanceVariation\$"
        : 'Calculating reward...';

    return MouseRegion(
      onEnter: (_) => setState(() => showBalanceBreakdown = true),
      onExit: (_) => setState(() => showBalanceBreakdown = false),
      child: Container(
        margin: EdgeInsets.only(left: 20, right: 20),
        padding: EdgeInsets.all(12),
        width: 312,
        decoration: BoxDecoration(
          color: showBalanceBreakdown 
              ? palette.secondary 
              : palette.secondaryDark,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          variationText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: palette.mainTextColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Papyrus',
          ),
        ),
      ),
    );
  }

  Widget _buildGlobalStats(ThemePalette palette) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.secondaryDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: showBalanceBreakdown
          ? _buildBalanceBreakdown(palette)
          : Column(
              children: globalStats
                  .map((stat) => SingleGlobalStat(globalStat: stat))
                  .toList(),
            ),
    );
  }

  Widget _buildBalanceBreakdown(ThemePalette palette) {
    if (currentPlayerId == null || _cachedBalanceVariation == null) {
      return Text(
        'Loading...',
        style: TextStyle(color: palette.mainTextColor),
      );
    }

    final playerId = currentPlayerId!;
    final isCurrentPlayerWinner = isWinner(playerId);
    
    return Column(
      children: [
        _buildBreakdownRow(
          palette,
          'Base Prize:',
          '${isCurrentPlayerWinner ? 100 : 20}',
        ),
        _buildBreakdownRow(
          palette,
          'Pool Share:',
          '${calculatePoolShare(isCurrentPlayerWinner)}',
        ),
        _buildBreakdownRow(palette, 'Challenge Reward:', '0'),
        Divider(color: palette.primary, thickness: 2),
        _buildBreakdownRow(
          palette,
          'Total:',
          '$_cachedBalanceVariation',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(
    ThemePalette palette,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.secondaryLight,
                fontSize: isTotal ? 16 : 14,
                fontFamily: 'Papyrus',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.mainTextColor,
                fontSize: isTotal ? 20 : 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Papyrus',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttributesHeader() {
    final screenWidth = MediaQuery.of(context).size.width * 0.75;
    final decorationBarWidth = 4.8;
    final avatarWidth = 81.6;
    final avatarMargin = 20.0;
    final nameWidth = screenWidth * 0.25;
    final totalStatWidth =
        screenWidth -
        decorationBarWidth -
        avatarWidth -
        avatarMargin -
        nameWidth;
    final statWidth = totalStatWidth / widget.postGameAttributes.length;

    return Container(
      width: screenWidth,
      height: 80,
      child: Row(
        children: [
          SizedBox(width: decorationBarWidth),
          SizedBox(width: avatarWidth + avatarMargin),
          SizedBox(width: nameWidth),
          ...widget.postGameAttributes.map(
            (attr) => SizedBox(
              width: statWidth,
              child: attr.isGrouped
                  ? GroupedPostGameAttributeHeader(
                      attribute: attr,
                      sortOrders: sortOrders,
                      onSort: _handleSort,
                      onSelect: () =>
                          setState(() => selectedAttribute = attr.key),
                    )
                  : PostGameAttributeHeader(
                      attribute: attr,
                      sortOrder: sortOrders[attr.key] ?? SortOrder.unsorted,
                      onSort: () => _handleSort(attr.key),
                      onSelect: () =>
                          setState(() => selectedAttribute = attr.key),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSort(String attribute) {
    setState(() {
      final current = sortOrders[attribute] ?? SortOrder.unsorted;

      sortOrders.clear();

      switch (current) {
        case SortOrder.unsorted:
          sortOrders[attribute] = SortOrder.descending;
          _sortPlayers(attribute, SortOrder.descending);
          break;
        case SortOrder.descending:
          sortOrders[attribute] = SortOrder.ascending;
          _sortPlayers(attribute, SortOrder.ascending);
          break;
        case SortOrder.ascending:
          sortOrders[attribute] = SortOrder.unsorted;
          sortedPlayers = List.from(allPlayers);
          break;
      }
    });
  }

  void _sortPlayers(String attribute, SortOrder order) {
    sortedPlayers = List.from(allPlayers);

    sortedPlayers.sort((a, b) {
      if (a.postGameStats == null || b.postGameStats == null) return 0;

      var aValue = a.postGameStats[attribute];
      var bValue = b.postGameStats[attribute];

      if (aValue is String && bValue is String) {
        if (attribute == 'combatRecord') {
          var aWins = int.tryParse(aValue.split('/')[0]) ?? 0;
          var bWins = int.tryParse(bValue.split('/')[0]) ?? 0;
          return order == SortOrder.ascending
              ? aWins.compareTo(bWins)
              : bWins.compareTo(aWins);
        }
        return order == SortOrder.ascending
            ? aValue.compareTo(bValue)
            : bValue.compareTo(aValue);
      }

      var aNum = (aValue is num) ? aValue : 0;
      var bNum = (bValue is num) ? bValue : 0;

      return order == SortOrder.ascending
          ? aNum.compareTo(bNum)
          : bNum.compareTo(aNum);
    });
  }

  void _calculateUniqueItems() {
    for (var player in allPlayers) {
      if (player.collectedItems != null && player.postGameStats != null) {
        player.postGameStats['itemsObtained'] = player.collectedItems!.length;
      }
    }
  }

  void _calculateTilesVisitedPercentage() {
    if (totalTerrainTiles == 0) {
      return;
    }

    for (var player in allPlayers) {
      final historyLength = player.positionHistory.length;

      if (player.postGameStats != null) {
        final percentage = _calculateInteractionPercentage(
          historyLength,
          totalTerrainTiles,
        );
        player.postGameStats['tilesVisited'] = percentage;
      }
    }
  }

  void _calculatePlayerStats() {
    _calculateUniqueItems();
    _calculateTilesVisitedPercentage();
  }

  void _computeTotalTerrainTiles() {
    if (currentRoom == null) {
      return;
    }

    try {
      final gameMap = currentRoom!["gameMap"];
      if (gameMap == null) {
        return;
      }

      if (gameMap is Map) {
        final tiles = gameMap["tiles"];
        if (tiles == null) {
          return;
        }

        if (tiles is List) {
          totalTerrainTiles = _findTotalTerrainTiles(tiles);
        }
      }
    } catch (e, stackTrace) {
      print('ERROR computing total terrain tiles: $e');
      print('Stack trace: $stackTrace');
    }
  }

  void _computeTotalDoors() {
    if (currentRoom == null) {
      return;
    }

    try {
      final gameMap = currentRoom!["gameMap"];
      if (gameMap == null) {
        return;
      }

      if (gameMap is Map) {
        final tiles = gameMap["tiles"];
        if (tiles == null) {
          return;
        }

        if (tiles is List) {
          totalDoors = _findTotalDoors(tiles);
        }
      }
    } catch (e, stackTrace) {
      print('ERROR computing total doors: $e');
      print('Stack trace: $stackTrace');
    }
  }

  int _countTiles(bool Function(int) condition, List<dynamic> grid) {
    int count = 0;
    for (var row in grid) {
      if (row is List) {
        for (var tile in row) {
          if (tile is int && condition(tile)) {
            count++;
          }
        }
      }
    }
    return count;
  }

  int _findTotalTerrainTiles(List<dynamic> grid) {
    const wallTileType = 4;
    return _countTiles((tile) => tile < wallTileType, grid);
  }

  int _findTotalDoors(List<dynamic> grid) {
    const doorTileType = 5;
    return _countTiles((tile) => tile >= doorTileType, grid);
  }

  double _calculateInteractionPercentage(int elementCount, int maxElement) {
    if (maxElement == 0) {
      return -1.0;
    }
    const totalPercentage = 100.0;
    return double.parse(
      ((elementCount / maxElement) * totalPercentage).toStringAsFixed(2),
    );
  }

  Widget _buildBottomContainer(ThemePalette palette) {
    return Container(
      height: 80,
      alignment: Alignment.center,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MenuPage()),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: palette.invertedTextColor,
          padding: EdgeInsets.symmetric(horizontal: 60, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(48),
            side: BorderSide(color: palette.primary, width: 2),
          ),
          elevation: 4,
        ).copyWith(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.hovered)) {
              return palette.primaryDark;
            }
            return palette.primary;
          }),
        ),
        child: Text(
          'FOOTER.QUIT'.tr(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Papyrus',
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}