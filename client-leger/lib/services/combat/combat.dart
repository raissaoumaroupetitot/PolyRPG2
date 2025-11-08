import 'dart:async';
import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/models/combat_result.dart';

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