import 'package:flutter/material.dart';
import 'dart:async';
import 'package:client_leger/interfaces/player.dart';

// Combat Result Model
class CombatResult {
  final int total;
  final int diceValue;
  
  CombatResult({required this.total, required this.diceValue});
}

// Main Combat Modal Widget
class CombatModalWidget extends StatefulWidget {
  final Player activePlayer;
  final Player opponent;
  final VoidCallback onClose;
  final Function() onAttack;
  final Function() onEvade;
  
  const CombatModalWidget({
    Key? key,
    required this.activePlayer,
    required this.opponent,
    required this.onClose,
    required this.onAttack,
    required this.onEvade,
  }) : super(key: key);

  @override
  State<CombatModalWidget> createState() => _CombatModalWidgetState();
}

class _CombatModalWidgetState extends State<CombatModalWidget> {
  late CombatService _combatService;
  late StreamSubscription _combatSubscription;
  int combatTurnTime = 30;
  
  @override
  void initState() {
    super.initState();
    _combatService = CombatService(
      activePlayer: widget.activePlayer,
      opponent: widget.opponent,
    );
    _combatService.initSocketListeners();
    
    _combatSubscription = _combatService.combatTurnTimeStream.listen((time) {
      setState(() {
        combatTurnTime = time;
      });
    });
  }
  
  @override
  void dispose() {
    _combatService.removeListeners();
    _combatSubscription.cancel();
    super.dispose();
  }
  
  bool canEvade() {
    return _combatService.isCurrentTurn() && 
           _combatService.evasionLeft() && 
           _combatService.canAttackOrEvade;
  }
  
  bool canAttack() {
    return _combatService.isCurrentTurn() && _combatService.canAttackOrEvade;
  }
  
  void triggerAttack() {
    if (_combatService.canAttackOrEvade) {
      widget.onAttack();
    }
    _combatService.canAttackOrEvade = false;
  }
  
  void triggerEvade() {
    if (_combatService.canAttackOrEvade) {
      widget.onEvade();
    }
    _combatService.canAttackOrEvade = false;
  }

  String _getAvatarUrl(dynamic avatar) {
    if (avatar == null) return 'assets/images/icones/D4.png';
    if (avatar is String) return avatar;
    if (avatar is Map && avatar['src'] != null) return avatar['src'];
    return 'assets/images/icones/D4.png';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Container(
      width: size.width * 0.7,
      height: size.height * 0.9,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF121211),  // rgb(18, 18, 17)
            Color(0xFF282424),  // rgb(40, 36, 36)
            Color(0xFF514c3e),  // #514c3e
          ],
          stops: [0.0, 0.5, 1.0],
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              // Top Section (20%)
              Expanded(
                flex: 20,
                child: _buildTopSection(),
              ),
              // Middle Section (50%)
              Expanded(
                flex: 50,
                child: _buildMiddleSection(),
              ),
              // Bottom Section (30%)
              Expanded(
                flex: 30,
                child: _buildBottomSection(),
              ),
            ],
          ),
          // Turn Message Overlay
          _buildTurnMessage(),
          // Close Button
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.white, size: 24),
              onPressed: widget.onClose,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTurnMessage() {
    return Positioned(
      top: MediaQuery.of(context).size.height * 0.225,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.45,
          height: MediaQuery.of(context).size.height * 0.1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                Color(0xE6FFF0A7),  // rgba(255, 240, 167, 0.9)
                Color(0xE6FFF0A7),
                Colors.transparent,
              ],
              stops: [0.0, 0.25, 0.75, 1.0],
            ),
            borderRadius: BorderRadius.circular(64),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _combatService.turnMessage,
              style: TextStyle(
                fontFamily: 'Franklin Gothic',
                fontWeight: FontWeight.bold,
                fontSize: 36,
                color: Colors.black,  // inverted-text-color
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildTopSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          flex: 35,
          child: CombatStatsBar(
            player: _combatService.activePlayer,
            isOnRightSide: false,
            isDamaged: !_combatService.isAttacker(_combatService.activePlayer),
          ),
        ),
        Expanded(
          flex: 20,
          child: TimerWidget(
            totalTime: combatTurnTime,
            timeRemaining: combatTurnTime,
          ),
        ),
        Expanded(
          flex: 35,
          child: CombatStatsBar(
            player: _combatService.opponent,
            isOnRightSide: true,
            isDamaged: !_combatService.isAttacker(_combatService.opponent),
          ),
        ),
      ],
    );
  }
  
  Widget _buildMiddleSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildPlayerSection(
          _combatService.activePlayer,
          _combatService.evasionsActivePlayer,
          isActive: _combatService.isAttacker(_combatService.activePlayer),
          isLeft: true,
        ),
        _buildDiceSection(
          _combatService.activePlayerResult,
        ),
        _buildDiceSection(
          _combatService.opponentResult,
        ),
        _buildPlayerSection(
          _combatService.opponent,
          _combatService.evasionsOpponent,
          isActive: _combatService.isAttacker(_combatService.opponent),
          isLeft: false,
        ),
      ],
    );
  }
  
  Widget _buildPlayerSection(Player player, List<bool> evasions, {required bool isActive, required bool isLeft}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 240,
          height: 240,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(48),
            border: Border.all(
              color: isActive ? Color(0xFFf95e4d) : Colors.white,  // warning-color
              width: 4.8,
            ),
            image: DecorationImage(
              image: NetworkImage(_getAvatarUrl(player.avatar)),
              fit: BoxFit.cover,
            ),
          ),
        ),
        SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: evasions.map((e) => Container(
            width: 40,
            height: 8,
            margin: EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: Color(0xFFFFF990),  // rgb(255, 249, 144) - primary color
              borderRadius: BorderRadius.circular(48),
            ),
          )).toList(),
        ),
        SizedBox(height: 8),
        Text(
          'Evade Points: ${evasions.length}',
          style: TextStyle(
            fontFamily: 'Papyrus',
            fontSize: 12.8,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
  
  Widget _buildDiceSection(CombatResult result) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.325,
      width: MediaQuery.of(context).size.width * 0.1,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 144,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.4),
              color: Color(0xFF3E3737),  // Darker, more muted background
            ),
            child: Center(
              child: Text(
                '${result.total}',
                style: TextStyle(
                  fontFamily: 'Papyrus',
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          DiceWidget(value: result.diceValue),
        ],
      ),
    );
  }
  
  Widget _buildBottomSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildActionButton(
          label: 'EVADE',
          imagePath: 'assets/images/icones/evade.png',
          onPressed: triggerEvade,
          isEnabled: canEvade(),
        ),
        Container(
          width: MediaQuery.of(context).size.width * 0.25,
          height: MediaQuery.of(context).size.height * 0.12,
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xFFFFF990), width: 1.6),  // primary color
            borderRadius: BorderRadius.circular(80),
          ),
          child: Center(
            child: Text(
              _combatService.combatStatus,
              style: TextStyle(
                fontFamily: 'Papyrus',
                fontSize: 20,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        _buildActionButton(
          label: 'ATTACK',
          imagePath: 'assets/images/icones/action.png',
          onPressed: triggerAttack,
          isEnabled: canAttack(),
        ),
      ],
    );
  }
  
  Widget _buildActionButton({
    required String label,
    required String imagePath,
    required VoidCallback onPressed,
    required bool isEnabled,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Papyrus',
            fontSize: 19.2,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: isEnabled ? onPressed : null,
          child: Opacity(
            opacity: isEnabled ? 1.0 : 0.35,
            child: Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black, width: 1),
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF272727),  // rgb(39, 39, 39)
                    Color(0xFF585858),  // rgb(88, 88, 88)
                    Color(0xFFa2a2a2),  // rgb(162, 162, 162)
                    Color(0xFFdcdcdc),  // rgb(220, 220, 220)
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
              ),
              child: Center(
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 1),
                    image: DecorationImage(
                      image: AssetImage(imagePath),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Supporting Widgets
class CombatStatsBar extends StatelessWidget {
  final Player player;
  final bool isOnRightSide;
  final bool isDamaged;
  
  const CombatStatsBar({
    Key? key,
    required this.player,
    required this.isOnRightSide,
    required this.isDamaged,
  }) : super(key: key);

  int _getPlayerHp(Player player) {
    if (player.attributes == null) return 100;
    if (player.attributes is Map && player.attributes['hp'] != null) {
      return player.attributes['hp'];
    }
    return 100;
  }

  int _getPlayerMaxHp(Player player) {
    if (player.attributes == null) return 100;
    if (player.attributes is Map && player.attributes['maxHp'] != null) {
      return player.attributes['maxHp'];
    }
    return 100;
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: isOnRightSide ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            player.name,
            style: TextStyle(
              fontFamily: 'Papyrus',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'HP: ${_getPlayerHp(player)}/${_getPlayerMaxHp(player)}',
            style: TextStyle(
              fontFamily: 'Papyrus',
              fontSize: 16,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class TimerWidget extends StatelessWidget {
  final int totalTime;
  final int timeRemaining;
  
  const TimerWidget({
    Key? key,
    required this.totalTime,
    required this.timeRemaining,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.1),
      child: Center(
        child: Text(
          '$timeRemaining',
          style: TextStyle(
            fontFamily: 'Papyrus',
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class DiceWidget extends StatefulWidget {
  final int value;
  
  const DiceWidget({Key? key, required this.value}) : super(key: key);
  
  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/icones/D4.png'),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
  
  void rollDice() {
    setState(() {});
  }
}

// Service Class
class CombatService {
  Player activePlayer;
  Player opponent;
  String turnMessage = "Your Turn!";
  String combatStatus = "Waiting...";
  bool canAttackOrEvade = true;
  
  CombatResult activePlayerResult = CombatResult(total: 0, diceValue: 1);
  CombatResult opponentResult = CombatResult(total: 0, diceValue: 1);
  
  List<bool> evasionsActivePlayer = [true, true];
  List<bool> evasionsOpponent = [true, true];
  
  final StreamController<int> _combatTurnTimeController = StreamController<int>.broadcast();
  Stream<int> get combatTurnTimeStream => _combatTurnTimeController.stream;
  
  CombatService({required this.activePlayer, required this.opponent});
  
  void initSocketListeners() {
    // Initialize socket listeners
    // Listen for combat events from server
  }
  
  void removeListeners() {
    _combatTurnTimeController.close();
  }
  
  bool isAttacker(Player player) {
    return player == activePlayer;
  }
  
  bool isCurrentTurn() {
    return true; // Implement turn logic based on your game state
  }
  
  bool evasionLeft() {
    return evasionsActivePlayer.isNotEmpty;
  }
  
  void resetPlayerHp(Player p1, Player p2) {
    // Reset HP logic if needed
  }
}