import 'package:client_leger/screens/settings/settings.dart';
import 'package:client_leger/screens/shop/shop.dart';
import 'package:client_leger/screens/menu/menu.dart';
import 'package:client_leger/widgets/header/app_header.dart';
import 'package:client_leger/services/authentification/logout_flow.dart';
import 'package:flutter/material.dart';

// Models
class Player {
  final String id;
  final String name;
  final String avatarSrc;
  final bool isDisconnected;
  final bool isBot;
  final bool isAdmin;
  final Map<String, dynamic> postGameStats;
  
  Player({
    required this.id,
    required this.name,
    required this.avatarSrc,
    this.isDisconnected = false,
    this.isBot = false,
    this.isAdmin = false,
    required this.postGameStats,
  });
}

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
  final bool isGrouped; // New field to identify grouped attributes
  final List<String>? groupKeys; // Keys for sub-sorting (e.g., ['victories', 'draws', 'defeats'])
  
  PostGameAttribute({
    required this.id,
    required this.key,
    required this.displayText,
    this.isGrouped = false,
    this.groupKeys,
  });
}

enum SortOrder { unsorted, ascending, descending }

// Main Widget
class PostGameLobby extends StatefulWidget {
  final String currentPlayerId;
  final VoidCallback? onQuit;
  final int balanceUpdate;
  final int winnerPrize;
  final int loserPrize;
  final bool isCurrentPlayerWinner;
  final int poolShare;
  final int rewardChallenge;
  final List<GlobalStat> globalStats;
  final List<Player> players;
  final List<PostGameAttribute> postGameAttributes;

  const PostGameLobby({
    Key? key,
    this.currentPlayerId = 'player1',
    this.onQuit,
    this.balanceUpdate = 67,
    this.winnerPrize = 100,
    this.loserPrize = 25,
    this.isCurrentPlayerWinner = false,
    this.poolShare = 30,
    this.rewardChallenge = 37,
    List<GlobalStat>? globalStats,
    List<Player>? players,
    List<PostGameAttribute>? postGameAttributes,
  })  : globalStats = globalStats ?? const [],
        players = players ?? const [],
        postGameAttributes = postGameAttributes ?? const [],
        super(key: key);

  @override
  State<PostGameLobby> createState() => _PostGameLobbyState();
}

class _PostGameLobbyState extends State<PostGameLobby> {
  bool showBalanceBreakdown = false;
  String selectedAttribute = '';
  Map<String, SortOrder> sortOrders = {};
  List<Player> sortedPlayers = [];

  @override
  void initState() {
    super.initState();
    sortedPlayers = List.from(widget.players);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
           colors: [
              Color(0xFF131312),
              Color(0xFF363030),
              Color(0xFF514c3e),
            ],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Column(
          children: [
            AppHeader(
              title: 'Fin de partie',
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
                          child: ListView.builder(
                            itemCount: sortedPlayers.length,
                            itemBuilder: (context, index) {
                              return PlayerStatistics(
                                player: sortedPlayers[index],
                                selectedAttribute: selectedAttribute,
                                isCurrentPlayer: sortedPlayers[index].id == widget.currentPlayerId,
                                isWinner: index == 0 && sortOrders.isEmpty,
                                postGameAttributes: widget.postGameAttributes,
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
          'Reward: ${widget.balanceUpdate}',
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
              children: widget.globalStats
                  .map((stat) => SingleGlobalStat(globalStat: stat))
                  .toList(),
            ),
    );
  }

  Widget _buildBalanceBreakdown() {
    return Column(
      children: [
        _buildBreakdownRow(
          'Base Prize:',
          '${widget.isCurrentPlayerWinner ? widget.winnerPrize : widget.loserPrize}',
        ),
        _buildBreakdownRow('Pool Share:', '${widget.poolShare}'),
        _buildBreakdownRow('Challenge Reward:', '${widget.rewardChallenge}'),
        Divider(color: Color(0xFFfff990), thickness: 2),
        _buildBreakdownRow(
          'Total:',
          '${widget.balanceUpdate}',
          isTotal: true,
        ),
      ],
    );
  }

  Widget _buildBreakdownRow(String label, String value, {bool isTotal = false}) {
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
    final totalStatWidth = screenWidth - decorationBarWidth - avatarWidth - avatarMargin - nameWidth;
    final statWidth = totalStatWidth / widget.postGameAttributes.length;

    return Container(
      width: screenWidth,
      height: 80,
      child: Row(
        children: [
          SizedBox(width: decorationBarWidth),
          SizedBox(width: avatarWidth + avatarMargin),
          SizedBox(width: nameWidth),
          ...widget.postGameAttributes.map((attr) => SizedBox(
                width: statWidth,
                child: attr.isGrouped
                    ? GroupedPostGameAttributeHeader(
                        attribute: attr,
                        sortOrders: sortOrders,
                        onSort: _handleSort,
                        onSelect: () => setState(() => selectedAttribute = attr.key),
                      )
                    : PostGameAttributeHeader(
                        attribute: attr,
                        sortOrder: sortOrders[attr.key] ?? SortOrder.unsorted,
                        onSort: () => _handleSort(attr.key),
                        onSelect: () => setState(() => selectedAttribute = attr.key),
                      ),
              )),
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
          sortedPlayers = List.from(widget.players);
          break;
      }
    });
  }

  void _sortPlayers(String attribute, SortOrder order) {
    sortedPlayers = List.from(widget.players);
    
    sortedPlayers.sort((a, b) {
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

// Single Global Stat Component
class SingleGlobalStat extends StatefulWidget {
  final GlobalStat globalStat;

  const SingleGlobalStat({Key? key, required this.globalStat}) : super(key: key);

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

// Grouped Post Game Attribute Header (for W/D/L)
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
  State<GroupedPostGameAttributeHeader> createState() => _GroupedPostGameAttributeHeaderState();
}

class _GroupedPostGameAttributeHeaderState extends State<GroupedPostGameAttributeHeader> {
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
            // Sort buttons row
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
            // Label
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
    return Icon(icon, color: Colors.white70, size: 16);
  }
}

// Post Game Attribute Header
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
  State<PostGameAttributeHeader> createState() => _PostGameAttributeHeaderState();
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
    return Icon(icon, color: Colors.white70, size: 20);
  }
}

// Player Statistics Component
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
    final totalStatWidth = screenWidth - decorationBarWidth - avatarWidth - avatarMargin - nameWidth;
    final statWidth = totalStatWidth / postGameAttributes.length;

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
              ? [
                  Colors.transparent,
                  Color(0x26FFF098),
                  Color(0x40FFF098),
                ]
              : player.isDisconnected
                  ? [
                      Colors.transparent,
                      Color(0x33B50505),
                      Color(0x40B50505),
                    ]
                  : [
                      Colors.transparent,
                      Color(0x33848484),
                      Color(0x40A3A3A3),
                    ],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: decorationBarWidth,
            height: 80,
            decoration: BoxDecoration(
              color: player.isDisconnected
                  ? Color(0xFFC82020)
                  : isCurrentPlayer
                      ? Color(0xFFfff990)
                      : Color(0xFFd0d0e0),
              border: Border.all(color: Colors.white.withOpacity(0.05), width: 0.5),
            ),
          ),
          Container(
            width: avatarWidth,
            height: 81.6,
            margin: EdgeInsets.only(right: avatarMargin),
            child: ClipRRect(
              child: ColorFiltered(
                colorFilter: player.isDisconnected
                    ? ColorFilter.mode(Colors.grey, BlendMode.saturation)
                    : ColorFilter.mode(Colors.transparent, BlendMode.multiply),
                child: Image.asset(
                  player.avatarSrc,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Color(0xFF454545),
                      child: Icon(Icons.person, size: 40, color: Colors.white54),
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
                    errorBuilder: (context, error, stackTrace) {
                      return SizedBox(width: 40, height: 60);
                    },
                  ),
                  SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    player.name,
                    style: TextStyle(
                      color: player.isDisconnected ? Color(0xFF969696) : Colors.white,
                      fontSize: 16,
                      fontFamily: 'Papyrus',
                      fontWeight: FontWeight.bold,
                      decoration: player.isDisconnected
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
                    errorBuilder: (context, error, stackTrace) {
                      return SizedBox(width: 40, height: 60);
                    },
                  ),
                ],
              ],
            ),
          ),
          ...postGameAttributes.map((attr) {
            if (attr.isGrouped && attr.groupKeys != null) {
              // Display grouped stats as "W/D/L"
              final values = attr.groupKeys!.map((key) => 
                '${player.postGameStats[key] ?? 0}'
              ).join('/');
              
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
              // Display regular stat
              return SizedBox(
                width: statWidth,
                child: Center(
                  child: Text(
                    '${player.postGameStats[attr.key] ?? 0}',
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

// MOCK DATA FOR TESTING
List<Player> getMockPlayers() {
  return [
    Player(
      id: 'player1',
      name: 'Monkey D. Luffy',
      avatarSrc: 'assets/images/characters/Zeus.webp',
      isDisconnected: false,
      isBot: false,
      isAdmin: true,
      postGameStats: {
        'combats': 8,
        'victories': 6,
        'draws': 1,
        'defeats': 1,
        'damageDealt': 24,
        'damageTaken': 12,
        'itemsObtained': 5,
        'tilesVisited': 32,
      },
    ),
    Player(
      id: 'player2',
      name: 'Roronoa Zoro',
      avatarSrc: 'assets/images/characters/Poseidon.webp',
      isDisconnected: false,
      isBot: false,
      isAdmin: false,
      postGameStats: {
        'combats': 7,
        'victories': 5,
        'draws': 0,
        'defeats': 2,
        'damageDealt': 28,
        'damageTaken': 15,
        'itemsObtained': 3,
        'tilesVisited': 28,
      },
    ),
    Player(
      id: 'player3',
      name: 'Nami',
      avatarSrc: 'assets/images/characters/Aphrodite.webp',
      isDisconnected: false,
      isBot: true,
      isAdmin: false,
      postGameStats: {
        'combats': 4,
        'victories': 2,
        'draws': 1,
        'defeats': 1,
        'damageDealt': 11,
        'damageTaken': 8,
        'itemsObtained': 7,
        'tilesVisited': 25,
      },
    ),
    Player(
      id: 'player4',
      name: 'Usopp',
      avatarSrc: 'assets/images/characters/Artemis.webp',
      isDisconnected: true,
      isBot: false,
      isAdmin: false,
      postGameStats: {
        'combats': 3,
        'victories': 1,
        'draws': 0,
        'defeats': 2,
        'damageDealt': 7,
        'damageTaken': 18,
        'itemsObtained': 2,
        'tilesVisited': 18,
      },
    ),
    Player(
      id: 'player5',
      name: 'Sanji',
      avatarSrc: 'assets/images/characters/Dionysus.webp',
      isDisconnected: false,
      isBot: false,
      isAdmin: false,
      postGameStats: {
        'combats': 6,
        'victories': 4,
        'draws': 1,
        'defeats': 1,
        'damageDealt': 19,
        'damageTaken': 10,
        'itemsObtained': 4,
        'tilesVisited': 30,
      },
    ),
    Player(
      id: 'player6',
      name: 'Tony Tony Chopper',
      avatarSrc: 'assets/images/characters/Demeter.webp',
      isDisconnected: false,
      isBot: false,
      isAdmin: false,
      postGameStats: {
        'combats': 5,
        'victories': 3,
        'draws': 0,
        'defeats': 2,
        'damageDealt': 13,
        'damageTaken': 14,
        'itemsObtained': 6,
        'tilesVisited': 22,
      },
    ),
  ];
}

List<PostGameAttribute> getMockAttributes() {
  return [
    PostGameAttribute(id: '1', key: 'combats', displayText: 'Combats'),
    PostGameAttribute(
      id: '2', 
      key: 'wdl', 
      displayText: 'W/D/L',
      isGrouped: true,
      groupKeys: ['victories', 'draws', 'defeats'],
    ),
    PostGameAttribute(id: '5', key: 'damageDealt', displayText: 'Damage Dealt'),
    PostGameAttribute(id: '6', key: 'damageTaken', displayText: 'Damage Taken'),
    PostGameAttribute(id: '7', key: 'itemsObtained', displayText: 'Items Obtained'),
    PostGameAttribute(id: '8', key: 'tilesVisited', displayText: 'Tiles Visited'),
  ];
}

List<GlobalStat> getMockGlobalStats() {
  return [
    GlobalStat(id: '1', key: 'gameLength', displayText: 'Game Length', value: 10),
    GlobalStat(id: '2', key: 'nTurns', displayText: 'Number of Turns', value: 1),
    GlobalStat(id: '3', key: 'globalTilesVisitedPct', displayText: '% Global Tiles Visited', value: 8),
    GlobalStat(id: '4', key: 'DoorsInteractedPct', displayText: '% Doors Interacted', value: 5),
    GlobalStat(id: '5', key: 'nFlagBearers', displayText: 'Nb of Flag Bearers', value: 1),
  ];
}

// Example usage in your app:
class PostGameLobbyExample extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PostGameLobby(
      currentPlayerId: 'player2',
      onQuit: () {
        print('Quit button pressed');
      },
      balanceUpdate: 67,
      winnerPrize: 100,
      loserPrize: 25,
      isCurrentPlayerWinner: false,
      poolShare: 30,
      rewardChallenge: 37,
      globalStats: getMockGlobalStats(),
      players: getMockPlayers(),
      postGameAttributes: getMockAttributes(),
    );
  }
}