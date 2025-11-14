import 'dart:async';

import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:flutter/material.dart';
import 'package:client_leger/interfaces/player.dart';

class GlobalStat {
  final String id;
  final String key;
  final String displayText;
  final dynamic value;

  GlobalStat({
    required this.id,
    required this.key,
    required this.displayText,
    required this.value,
  });
}

class PostGameAttribute {
  final String id;
  final String key;
  final String displayText;
  final bool isGrouped;
  final List<String>? groupKeys;

  PostGameAttribute({
    required this.id,
    required this.key,
    required this.displayText,
    this.isGrouped = false,
    this.groupKeys,
  });
}

enum SortOrder { unsorted, ascending, descending }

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

  @override
  void initState() {
    super.initState();
    socket = SocketService.I;
    socket?.connect();
    this.currentPlayerId = socket?.id ?? "";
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
        });
      }
    });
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
        displayText: 'Game Duration',
        value: gameDuration,
      ),
      GlobalStat(id: 'turns', key: 'turns', displayText: 'Turns', value: turns),
      GlobalStat(
        id: 'global-tiles-visited',
        key: 'globalTilesVisited',
        displayText: 'Global Tiles Visited',
        value: globalTilesVisitedPercentage >= 0
            ? '${globalTilesVisitedPercentage.toStringAsFixed(2)}%'
            : 'NA',
      ),
      GlobalStat(
        id: 'doors-interacted',
        key: 'doorsInteracted',
        displayText: 'Doors Interacted',
        value: doorsInteractedPercentage,
      ),
    ];

    if (_isFlagMode()) {
      globalStats.add(
        GlobalStat(
          id: 'flag-bearers',
          key: 'nbFlagBearers',
          displayText: 'Flag Bearers',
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
    final player = allPlayers.firstWhere(
      (player) => player.id == id,
      orElse: () {
        throw Exception(
          "Player with id $currentPlayerId not found for computeBalanceVariation",
        );
      },
    );
    if (_isFlagMode()) {
      return player.inventory.any((item) => item["id"] == 21);
    }
    return player.postGameStats.victories == 3;
  }

  int computeBalanceVariation() {
    final playerId = currentPlayerId ?? 'xd';
    final isCurrentPlayerWinner = isWinner(playerId);
    final basePrize = isCurrentPlayerWinner ? 100 : 20;
    final poolShare = calculatePoolShare(isCurrentPlayerWinner);

    final balanceVariation = basePrize + poolShare;
    //TODO: !!!!!
    //userAccountService.adjustBalance(balanceVariation, true);
    return balanceVariation;
  }

  int calculatePoolShare(bool isWinner) {
    final entryFee = currentRoom!["entryFee"] ?? 0;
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
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF131312), Color(0xFF363030), Color(0xFF514c3e)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Column(
          children: [
            AppHeader(
              title: _isFlagMode()
                  ? "Post-Game Lobby: CTF"
                  : "Post-Game Lobby: Classic",
              //title: sortedPlayers[0].id,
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
                        _buildBalanceVariation(),
                        SizedBox(height: 20),
                        _buildGlobalStats(),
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
                                    color: Color(0xFFfff990),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: sortedPlayers.length,
                                  itemBuilder: (context, index) {
                                    final playerId = sortedPlayers[index].id;

                                    return PlayerStatistics(
                                      player: sortedPlayers[index],
                                      selectedAttribute: selectedAttribute,
                                      isCurrentPlayer:
                                          sortedPlayers[index].id ==
                                          currentPlayerId,
                                      // isWinner: isWinner(sortedPlayers[index].id),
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
            _buildBottomContainer(),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceVariation() {
    return MouseRegion(
      onEnter: (_) => setState(() => showBalanceBreakdown = true),
      onExit: (_) => setState(() => showBalanceBreakdown = false),
      child: Container(
        margin: EdgeInsets.only(left: 20, right: 20),
        padding: EdgeInsets.all(12),
        width: 312,
        decoration: BoxDecoration(
          color: showBalanceBreakdown ? Color(0xFF646464) : Color(0xFF454545),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'Reward: ${computeBalanceVariation()}',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Papyrus',
          ),
        ),
      ),
    );
  }

  Widget _buildGlobalStats() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF454545),
        borderRadius: BorderRadius.circular(16),
      ),
      child: showBalanceBreakdown
          ? _buildBalanceBreakdown()
          : Column(
              children: globalStats
                  .map((stat) => SingleGlobalStat(globalStat: stat))
                  .toList(),
            ),
    );
  }

  Widget _buildBalanceBreakdown() {
    final playerId = currentPlayerId ?? "xd";
    return Column(
      children: [
        _buildBreakdownRow('Base Prize:', '${isWinner(playerId) ? 100 : 20}'),
        _buildBreakdownRow(
          'Pool Share:',
          '${calculatePoolShare(isWinner(playerId))}',
        ),
        _buildBreakdownRow('Challenge Reward:', '0'), // TEMPORARY
        Divider(color: Color(0xFFfff990), thickness: 2),
        _buildBreakdownRow(
          'Total:',
          '${computeBalanceVariation()}',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(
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
                color: Color(0xFF969696),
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
                color: Colors.white,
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

  Widget _buildBottomContainer() {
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
          backgroundColor: Color(0xFFFFF990),
          foregroundColor: Color(0xFF1a1a1a),
          padding: EdgeInsets.symmetric(horizontal: 60, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(48),
            side: BorderSide(color: Color(0xFFFFF990), width: 2),
          ),
          elevation: 4,
        ),
        child: Text(
          'QUIT',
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

class SingleGlobalStat extends StatefulWidget {
  final GlobalStat globalStat;

  const SingleGlobalStat({Key? key, required this.globalStat})
    : super(key: key);

  @override
  State<SingleGlobalStat> createState() => _SingleGlobalStatState();
}

class _SingleGlobalStatState extends State<SingleGlobalStat> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        transform: Matrix4.identity()..scale(isHovered ? 1.05 : 1.0),
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isHovered ? Color(0x0CFFF098) : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              flex: 6,
              child: Text(
                '${widget.globalStat.displayText}:',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF969696),
                  fontSize: 14,
                  fontFamily: 'Papyrus',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(
                '${widget.globalStat.value}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontFamily: 'Papyrus',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GroupedPostGameAttributeHeader extends StatefulWidget {
  final PostGameAttribute attribute;
  final Map<String, SortOrder> sortOrders;
  final Function(String) onSort;
  final VoidCallback onSelect;

  const GroupedPostGameAttributeHeader({
    Key? key,
    required this.attribute,
    required this.sortOrders,
    required this.onSort,
    required this.onSelect,
  }) : super(key: key);

  @override
  State<GroupedPostGameAttributeHeader> createState() =>
      _GroupedPostGameAttributeHeaderState();
}

class _GroupedPostGameAttributeHeaderState
    extends State<GroupedPostGameAttributeHeader> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    final groupKeys = widget.attribute.groupKeys ?? [];

    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: Container(
        height: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: groupKeys.map((key) {
                final sortOrder = widget.sortOrders[key] ?? SortOrder.unsorted;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: GestureDetector(
                    onTap: () => widget.onSort(key),
                    child: _buildMiniSortIcon(sortOrder),
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 4),
            Text(
              widget.attribute.displayText,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isHovered ? Color(0xFFfff990) : Colors.white,
                fontSize: isHovered ? 12.5 : 11.2,
                fontFamily: 'Papyrus',
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniSortIcon(SortOrder sortOrder) {
    IconData icon;
    switch (sortOrder) {
      case SortOrder.ascending:
        icon = Icons.arrow_upward;
        break;
      case SortOrder.descending:
        icon = Icons.arrow_downward;
        break;
      case SortOrder.unsorted:
      default:
        icon = Icons.unfold_more;
        break;
    }
    return Icon(icon, color: Colors.white70, size: 24);
  }
}

class PostGameAttributeHeader extends StatefulWidget {
  final PostGameAttribute attribute;
  final SortOrder sortOrder;
  final VoidCallback onSort;
  final VoidCallback onSelect;

  const PostGameAttributeHeader({
    Key? key,
    required this.attribute,
    required this.sortOrder,
    required this.onSort,
    required this.onSelect,
  }) : super(key: key);

  @override
  State<PostGameAttributeHeader> createState() =>
      _PostGameAttributeHeaderState();
}

class _PostGameAttributeHeaderState extends State<PostGameAttributeHeader> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovered = true),
      onExit: (_) => setState(() => isHovered = false),
      child: GestureDetector(
        onTap: widget.onSort,
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          transform: Matrix4.identity()..scale(isHovered ? 1.05 : 1.0),
          height: 80,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSortIcon(),
              SizedBox(height: 8),
              Text(
                widget.attribute.displayText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isHovered ? Color(0xFFfff990) : Colors.white,
                  fontSize: isHovered ? 12.5 : 11.2,
                  fontFamily: 'Papyrus',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortIcon() {
    IconData icon;
    switch (widget.sortOrder) {
      case SortOrder.ascending:
        icon = Icons.arrow_upward;
        break;
      case SortOrder.descending:
        icon = Icons.arrow_downward;
        break;
      case SortOrder.unsorted:
      default:
        icon = Icons.unfold_more;
        break;
    }
    return Icon(icon, color: Colors.white70, size: 28);
  }
}

bool _isPlayerDisconnected(Player player) {
  return player.status != null && (player.status == 'disconnected');
}

String _getAvatarSrc(Player player) {
  if (player.avatar != null && player.avatar is Map) {
    return player.avatar['src'] ?? 'assets/images/characters/default.webp';
  }
  return 'assets/images/characters/default.webp';
}

class PlayerStatistics extends StatelessWidget {
  final Player player;
  final String selectedAttribute;
  final bool isCurrentPlayer;
  final bool isWinner;
  final List<PostGameAttribute> postGameAttributes;

  const PlayerStatistics({
    Key? key,
    required this.player,
    required this.selectedAttribute,
    required this.isCurrentPlayer,
    required this.isWinner,
    required this.postGameAttributes,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
    final statWidth = totalStatWidth / postGameAttributes.length;
    final isDisconnected = _isPlayerDisconnected(player);

    return Container(
      width: screenWidth,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.08), width: 0.8),
        ),
        gradient: LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: isCurrentPlayer
              ? [Colors.transparent, Color(0x26FFF098), Color(0x40FFF098)]
              : isDisconnected
              ? [Colors.transparent, Color(0x33B50505), Color(0x40B50505)]
              : [Colors.transparent, Color(0x33848484), Color(0x40A3A3A3)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: decorationBarWidth,
            height: 80,
            decoration: BoxDecoration(
              color: isDisconnected
                  ? Color(0xFFC82020)
                  : isCurrentPlayer
                  ? Color(0xFFfff990)
                  : Color(0xFFd0d0e0),
              border: Border.all(
                color: Colors.white.withOpacity(0.05),
                width: 0.5,
              ),
            ),
          ),
          Container(
            width: avatarWidth,
            height: 81.6,
            margin: EdgeInsets.only(right: avatarMargin),
            child: ClipRRect(
              child: ColorFiltered(
                colorFilter: isDisconnected
                    ? ColorFilter.mode(Colors.grey, BlendMode.saturation)
                    : ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                child: Image.asset(
                  _getAvatarSrc(player),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Color(0xFF454545),
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.white54,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SizedBox(
            width: nameWidth,
            child: Row(
              children: [
                if (isWinner) ...[
                  Image.asset(
                    'assets/images/leaves/leafL_light.webp',
                    width: 40,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) =>
                        SizedBox(width: 40, height: 60),
                  ),
                  SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    player.name,
                    style: TextStyle(
                      color: isDisconnected ? Color(0xFF969696) : Colors.white,
                      fontSize: 16,
                      fontFamily: 'Papyrus',
                      fontWeight: FontWeight.bold,
                      decoration: isDisconnected
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
                if (isWinner) ...[
                  SizedBox(width: 8),
                  Image.asset(
                    'assets/images/leaves/leafR_light.webp',
                    width: 40,
                    height: 60,
                    errorBuilder: (context, error, stackTrace) =>
                        SizedBox(width: 40, height: 60),
                  ),
                ],
              ],
            ),
          ),
          ...postGameAttributes.map((attr) {
            if (attr.isGrouped && attr.groupKeys != null) {
              final values = attr.groupKeys!
                  .map((key) {
                    if (player.postGameStats != null &&
                        player.postGameStats is Map) {
                      return '${player.postGameStats[key] ?? 0}';
                    }
                    return '0';
                  })
                  .join('/');

              return SizedBox(
                width: statWidth,
                child: Center(
                  child: Text(
                    values,
                    style: TextStyle(
                      color: selectedAttribute == attr.key
                          ? Color(0xFFfff990)
                          : Colors.white,
                      fontSize: 18,
                      fontFamily: 'Papyrus',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            } else {
              final statValue =
                  (player.postGameStats != null && player.postGameStats is Map)
                  ? player.postGameStats[attr.key] ?? 0
                  : 0;

              final displayValue = attr.key == 'tilesVisited'
                  ? '$statValue%'
                  : '$statValue';

              return SizedBox(
                width: statWidth,
                child: Center(
                  child: Text(
                    displayValue,
                    style: TextStyle(
                      color: selectedAttribute == attr.key
                          ? Color(0xFFfff990)
                          : Colors.white,
                      fontSize: 18,
                      fontFamily: 'Papyrus',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }
          }),
        ],
      ),
    );
  }
}
