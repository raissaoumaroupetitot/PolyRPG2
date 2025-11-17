import 'dart:async';
import 'package:client_leger/interfaces/combat-players.dart';
import 'package:client_leger/interfaces/combat-result-details.dart';
import 'package:client_leger/interfaces/player.dart';
import 'package:client_leger/models/combat/combat-ui.dart';
import 'package:client_leger/models/combat_result.dart';
import 'package:client_leger/services/game/game-room-service.dart';
import 'package:client_leger/services/socket/socket_service.dart';
import 'package:rxdart/subjects.dart';

class CombatService {
  final GameRoomService gameRoomService;
  Player activePlayer;
  Player opponent;
  Player? attacker;
  Player? defender;
  String? turnMessage;
  String combatStatus = "";
  bool canAttackOrEvade = true;
  final int combatDialogTime = 2500;
  final int dialogsWhileInCombat = 1650;

  late CombatResult attackResult;
  late CombatResult defenseResult;

  CombatResult activePlayerResult = CombatResult(total: 0, diceValue: 1);
  CombatResult opponentResult = CombatResult(total: 0, diceValue: 1);

  List<bool> evasionsActivePlayer = [true, true];
  List<bool> evasionsOpponent = [true, true];

  final socket = SocketService.I;

  // final BehaviorSubject<bool> _isInCombatCtrl = BehaviorSubject<bool>.seeded(
  //   false,
  // );
  final BehaviorSubject<bool> _isActionAttackToggledCtrl =
      BehaviorSubject<bool>.seeded(false);
  final StreamController<int> _combatTurnTimeController =
      StreamController<int>.broadcast();
  final BehaviorSubject<Player?> _activePlayerInCombatCtrl =
      BehaviorSubject<Player?>.seeded(null);
  final BehaviorSubject<String> _turnMessageCtrl =
      BehaviorSubject<String>.seeded("");
  final BehaviorSubject<CombatResultDetails?> _combatResultsDetailsCtrl =
      BehaviorSubject<CombatResultDetails?>.seeded(null);
  final BehaviorSubject<String> _combatStatusCtrl =
      BehaviorSubject<String>.seeded("");

  final BehaviorSubject<Player> _opponentCtrl = BehaviorSubject<Player>();
  final BehaviorSubject<bool> _canAttackOrEvadeCtrl =
      BehaviorSubject<bool>.seeded(false);
  final _uiEvents = StreamController<CombatUIEvent>.broadcast();

  Stream<int> get combatTurnTimeStream => _combatTurnTimeController.stream;
  Stream<bool> get isActionAttackToggled$ => _isActionAttackToggledCtrl.stream;
  Stream<Player?> get activePlayerInCombat$ => _activePlayerInCombatCtrl.stream;
  Stream<String> get turnMessage$ => _turnMessageCtrl.stream;
  Stream<CombatResultDetails?> get combatResultDetails$ =>
      _combatResultsDetailsCtrl.stream;
  Stream<String> get combatStatusMsg => _combatStatusCtrl.stream;
  Stream<Player> get opponent$ => _opponentCtrl.stream;
  Stream<bool> get canAttackOrEvade$ => _canAttackOrEvadeCtrl.stream;
  Stream<CombatUIEvent> get uiEvents => _uiEvents.stream;

  CombatService({
    required this.activePlayer,
    required this.opponent,
    required this.gameRoomService,
  });

  void initSocketListeners() {
    // Initialize socket listeners
    // Listen for combat events from server
    socket.connect().then((_) {
      socket.on("combatTime", (timeRemaining) {
        _combatTurnTimeController.add(timeRemaining);
      });

      socket.on("combatTurnEnded", (combatData) {
        if (combatData is Map<String, dynamic>) {
          final parsed = Map<String, dynamic>.from(combatData);

          final combatPlayersJson = parsed["combatPlayers"];
          final failEvasion = parsed["failEvasion"] ?? false;

          final combatPlayers = CombatPlayers.fromJson(
            Map<String, dynamic>.from(combatPlayersJson),
          );

          onCombatTurnEnded(combatPlayers, failEvasion);
        }
      });

      socket.on("attackValues", (combatResultDetails) {
        if (combatResultDetails is Map<String, dynamic>) {
          final parsed = Map<String, dynamic>.from(combatResultDetails);
          final details = CombatResultDetails.fromJson(parsed);
          onAttackValues(details);
        }
      });

      socket.on("attackSuccess", (data) {
        if (data is Map<String, dynamic>) {
          // final parsed = Map<String, dynamic>.from(data);
          // final player = Player.fromJson(parsed);
          final parsed = Map<String, dynamic>.from(data);
          final attacker = Player.fromJson(parsed["attacker"]);
          final int damage = parsed["damage"];
          onAttackSuccess(attacker, damage);
        }
      });

      socket.on("attackFail", (data) {
        if (data is Map<String, dynamic>) {
          final parsed = Map<String, dynamic>.from(data);
          final attacker = Player.fromJson(parsed['attacker']);
          final int damage = parsed['damage'];
          final bool shouldDamageSelf = parsed['shouldDamageSelf'] ?? false;

          combatStatus = "${attacker.name} a échoué son attaque.";
          if (shouldDamageSelf) {
            onAttackFailWithArmor(damage);
          }
          _combatStatusCtrl.add(combatStatus);
        }
      });

      //         this.socketCommunicationService.on(
      //             ServerToClientEvent.EvasionFail,
      //             (player: Player) => {
      //                 this.combatStatus = this.translateService.instant('GAME.LOGS.EVADE_COMBAT_FAIL', { playerName: player?.name});
      //                 const evasionsLeft = this.isAttacker(this.activePlayer)
      //                     ? this.evasionsActivePlayer
      //                     : this.evasionsOpponent;
      //                 evasionsLeft.pop();
      //             }
      //         );

      socket.on("evasionFail", (player) {
        if (player is Map<String, dynamic>) {
          final p = Player.fromJson(player);
          combatStatus = "${p.name} a échoué son évasion.";
          final evasionsLeft = isAttacker(activePlayer)
              ? evasionsActivePlayer
              : evasionsOpponent;
          evasionsLeft.removeLast();
        }
      });

      //         this.socketCommunicationService.on(
      //             ServerToClientEvent.EvasionSuccess,
      //             (data: { listPlayers: Player[]; player: Player }) => {
      //                 this.onEvasion(data.player);
      //             }
      //         );

      //     onEvasion(player: Player) {
      //         this.openTempDialog({
      //             title: this.translateService.instant(DialogTitle.SuccessEvasion),
      //             message: this.translateService.instant('GAME.LOGS.EVADE_COMBAT_SUCCESS', { playerName: player?.name}),
      //             duration: INFO_DIALOG_TIME,
      //         }).subscribe(() => {
      //             this.isInCombat = false;
      //         });
      //     }

      socket.on("evasionSuccess", (data) {
        if (data is Map<String, dynamic>) {
          final listAllPlayersJson = data["listPlayers"] as List<dynamic>;
          final List<Player> listAllPlayers = listAllPlayersJson
              .map((json) => Player.fromJson(json as Map<String, dynamic>))
              .toList();

          final playerJson = data["player"] as Map<String, dynamic>;
          final player = Player.fromJson(playerJson);
          setPlayersOnCombatDone(listAllPlayers);
          _uiEvents.add(
            CombatUIEvent(
              title: "Évasion réussie",
              message: "${player.name} s'est evadé avec succès",
              durationMs: dialogsWhileInCombat,
              showOkButton: false,
              closeModal: true,
            ),
          );
          gameRoomService.setCombatState(false);
          _uiEvents.add(
            CombatUIEvent(closeModal: true, durationMs: dialogsWhileInCombat),
          );
          dispose();
        }
      });

      //       this.socketCommunicationService.on(ServerToClientEvent.CombatEnd, (data: { listPlayers: Player[]; player: Player }) => {
      //     this.setPlayersOnCombatDone(data.listPlayers);
      //     this.navigationService.players = data.listPlayers;
      //     this.combatService.onCombatEnd(data.player);
      // });

      socket.on("combatEnd", (data) {
        if (data is Map<String, dynamic>) {
          final listAllPlayersJson = data["listPlayers"] as List<dynamic>;
          final List<Player> listAllPlayers = listAllPlayersJson
              .map((json) => Player.fromJson(json as Map<String, dynamic>))
              .toList();

          final playerJson = data["player"] as Map<String, dynamic>;
          final player = Player.fromJson(playerJson);
          setPlayersOnCombatDone(listAllPlayers);
          if (gameRoomService.isInCombat()) {
            _uiEvents.add(
              CombatUIEvent(
                title: "Fin de Combat",
                message: "Le combat es terminé. Le gagnant est ${player.name}",
                durationMs: dialogsWhileInCombat,
                showOkButton: false,
                closeModal: true,
              ),
            );
          }
          gameRoomService.setCombatState(false);
          _uiEvents.add(
            CombatUIEvent(closeModal: true, durationMs: combatDialogTime),
          );
          dispose();
        }
      });

      //       setPlayersOnCombatDone(players: Player[]) {
      //     this.allPlayers = players;
      //     this.activePlayer.attributes.actionPoints -= 1;
      // }

      //       this.socketCommunicationService.on(ServerToClientEvent.CombatEnd, (data: { listPlayers: Player[]; player: Player }) => {
      //     this.setPlayersOnCombatDone(data.listPlayers);
      //     this.navigationService.players = data.listPlayers;
      //     this.combatService.onCombatEnd(data.player);
      // });

      // this.socketCommunicationService.on(ServerToClientEvent.EvasionSuccess, (data: { listPlayers: Player[]; player: Player }) => {
      //     this.setPlayersOnCombatDone(data.listPlayers);
      //     this.combatService.onEvasion(data.player);
      // });

      //         this.socketCommunicationService.on(
      //             ServerToClientEvent.DefaultCombatWin,
      //             () => {
      //                 this.onPlayerDisconnected();
      //                 this.isInCombat = false;
      //             }
      //         );

      socket.on("defaultCombatWin", (data) {
        gameRoomService.setCombatState(false);
        _uiEvents.add(
          CombatUIEvent(
            title: "Abandon de partie",
            message:
                "L'adversaire a abandonné la partie. Vous gagnez par défaut le combat.",
            durationMs: dialogsWhileInCombat,
            showOkButton: false,
            closeModal: true,
          ),
        );
        _uiEvents.add(
          CombatUIEvent(closeModal: true, durationMs: combatDialogTime),
        );
        dispose();
      });

      socket.on("updateStats", (data) {
        if (data is Map<String, dynamic>) {
          final parsed = Map<String, dynamic>.from(data);
          final combatPlayers = CombatPlayers.fromJson(parsed);

          if (isAttacker(activePlayer)) {
            activePlayer.attributes.attack =
                combatPlayers.attacker.attributes.attack;
            opponent.attributes.defense =
                combatPlayers.defender.attributes.defense;

            _activePlayerInCombatCtrl.add(activePlayer);
            // gameRoomService.setActivePlayer(activePlayer);
            _opponentCtrl.add(opponent);
          } else {
            activePlayer.attributes.defense =
                combatPlayers.defender.attributes.defense;
            opponent.attributes.attack =
                combatPlayers.attacker.attributes.attack;

            _activePlayerInCombatCtrl.add(activePlayer);
            // gameRoomService.setActivePlayer(activePlayer);
            _opponentCtrl.add(opponent);
          }
        }
      });

      //       this.socketCommunicationService.on(
      //     ServerToClientEvent.CombatTurnEnded,
      //     (data: { combatPlayers: CombatPlayers; failEvasion: boolean }) => {
      //         this.onCombatTurnEnded(data.combatPlayers, data.failEvasion);
      //     }
      // );

      // socket.on("startFight", (startFightData) {
      //   _isInCombatCtrl.add(true);
      //   if (_activePlayerCtrl.hasValue) {
      //     final player = _activePlayerCtrl.value;
      //     final currentPoints = player.attributes["actionPoints"] ?? 0;
      //     if (currentPoints > 0) {
      //       player.attributes["actionPoints"] = currentPoints - 1;
      //       _activePlayerCtrl.add(player);
      //     }
      //   }
      //   _isActionAttackToggledCtrl.add(false);
      // });

      // Evasion reussie
      // name s'est evsdé avec succès
    });
  }

  void triggerAttack() {
    if (_canAttackOrEvadeCtrl.value) {
      socket.emit("attackPlayer");
    }
    canAttackOrEvade = false;
    _canAttackOrEvadeCtrl.add(canAttackOrEvade);
  }

  void triggerEvade() {
    if (_canAttackOrEvadeCtrl.value) {
      final evaderId = socket.id;
      socket.emit("evadeCombat", evaderId);
    }
    canAttackOrEvade = false;
    _canAttackOrEvadeCtrl.add(canAttackOrEvade);
  }

  bool canAttack() {
    return isCurrentTurn() && _canAttackOrEvadeCtrl.value;
  }

  bool canEvade() {
    return isCurrentTurn() && evasionLeft() && _canAttackOrEvadeCtrl.value;
  }

  void setPlayersOnCombatDone(List<Player> listAllPlayers) {
    gameRoomService.setListPlayerState(listAllPlayers);
    // activePlayer.attributes.actionPoints -= 1;
    // gameRoomService.setActivePlayer(activePlayer);
  }

  //  this.socketCommunicationService.on(
  //       ServerToClientEvent.AttackValues,
  //       (combatResultDetails: CombatResultDetails) => {
  //           this.onAttackValues(combatResultDetails);
  //       }
  //   );

  //   onAttackFailWithArmor() {
  //     if (this.isAttacker(this.activePlayer)) {
  //         this.activePlayer.attributes.currentHp--;
  //     } else {
  //         this.opponent.attributes.currentHp--;
  //     }
  // }

  void initializeCombat(
    CombatPlayers combatPlayers,
    bool isActivePlayerAttacker,
  ) {
    activePlayer = isActivePlayerAttacker
        ? combatPlayers.attacker
        : combatPlayers.defender;
    opponent = isActivePlayerAttacker
        ? combatPlayers.defender
        : combatPlayers.attacker;

    _activePlayerInCombatCtrl.add(activePlayer);
    // gameRoomService.setActivePlayer(activePlayer);
    _opponentCtrl.add(opponent);
    attacker = combatPlayers.attacker;
    defender = combatPlayers.defender;
    gameRoomService.setCombatState(true);
    canAttackOrEvade = true;
    _canAttackOrEvadeCtrl.add(canAttackOrEvade);
    evasionsActivePlayer = [true, true];
    evasionsOpponent = [true, true];
    setTurnMessage();
  }

  void removeListeners() {
    socket.off("combatTime");
    socket.off("combatTurnEnded");
    socket.off("attackValues");
    socket.off("attackSuccess");
    socket.off("attackFail");
    socket.off("evasionFail");
    socket.off("evasionSuccess");
    socket.off("combatEnd");
    socket.off("defaultCombatWin");
    socket.off("updateStats");
  }

  void dispose() {
    removeListeners();
    _combatTurnTimeController.close();
    _combatResultsDetailsCtrl.close();
    _opponentCtrl.close();
    _activePlayerInCombatCtrl.close();
    _canAttackOrEvadeCtrl.close();
    _combatStatusCtrl.close();
    _isActionAttackToggledCtrl.close();
    _turnMessageCtrl.close();
    _uiEvents.close();
  }

  bool isAttacker(Player player) {
    // return player == _activePlayerCtrl.value;
    if (attacker == null) return false;
    return player.id == attacker!.id;
  }

  bool evasionLeft() {
    final evasionsLeft = isAttacker(activePlayer)
        ? evasionsActivePlayer
        : evasionsOpponent;
    return evasionsLeft.isNotEmpty;
  }

  void resetPlayerHp(Player p1, Player p2) {
    // Reset HP logic if needed
  }

  bool isCurrentTurn() {
    return socket.id == attacker?.id;
  }

  void onCombatTurnEnded(CombatPlayers combatPlayers, bool failEvasion) {
    attacker = combatPlayers.attacker;
    defender = combatPlayers.defender;
    canAttackOrEvade = true;
    _canAttackOrEvadeCtrl.add(canAttackOrEvade);
    setTurnMessage();
  }

  //   onCombatTurnEnded(combatPlayers: CombatPlayers, failEvasion: boolean) {
  //     if (!failEvasion) {
  //         this.activePlayerResult = this.determineStats(this.activePlayer);
  //         this.opponentResult = this.determineStats(this.opponent);
  //     }
  //     this.canAttackOrEvade = true;
  //     this.attacker = combatPlayers.attacker;
  //     this.defender = combatPlayers.defender;
  //     this.setTurnMessage();
  // }
  //   determineStats(player: Player) {
  //     return this.isAttacker(player) ? this.attackResult : this.defenseResult;
  // }
  // isAttacker(player: Player) {
  //     return this.attacker && player.id === this.attacker.id;
  // }
  // onEvasion(player: Player) {
  //     this.openTempDialog({
  //         title: this.translateService.instant(DialogTitle.SuccessEvasion),
  //         message: this.translateService.instant('GAME.LOGS.EVADE_COMBAT_SUCCESS', { playerName: player?.name}),
  //         duration: INFO_DIALOG_TIME,
  //     }).subscribe(() => {
  //         this.isInCombat = false;
  //     });
  // }
  // onAttackSuccess(Player player) {
  //   if (isAttacker(activePlayer)) {
  //     opponent.attributes.currentHp--;
  //     _opponentCtrl.add(opponent);
  //   } else {
  //     activePlayer.attributes.currentHp--;
  //     print("ACTIVE PLAYER BUG ?");
  //     _activePlayerInCombatCtrl.add(activePlayer);
  //     // gameRoomService.setActivePlayer(activePlayer);
  //   }

  //   // Joey6 a réussi son attaque.
  //   combatStatus = "${player.name} a réussi son attaque.";
  //   _combatStatusCtrl.add(combatStatus);
  //   //  this.translateService.instant(
  //   //   'GAME.LOGS.ATTACK_SUCCESS',
  //   //   {playerName: player?.name},
  //   // );
  // }

  void onAttackSuccess(Player attacker, int damage) {
    if (isAttacker(activePlayer)) {
      opponent.attributes.currentHp = (opponent.attributes.currentHp - damage)
          .clamp(0, 9999);
      _opponentCtrl.add(opponent);
    } else {
      activePlayer.attributes.currentHp =
          (activePlayer.attributes.currentHp - damage).clamp(0, 9999);
      _activePlayerInCombatCtrl.add(activePlayer);
    }

    combatStatus =
        "${attacker.name} a réussi son attaque avec $damage de dommage.";
    _combatStatusCtrl.add(combatStatus);
  }

  // onAttackFailWithArmor() {
  //   if (isAttacker(activePlayer)) {
  //     activePlayer.attributes.currentHp--;
  //     _activePlayerInCombatCtrl.add(activePlayer);
  //     // gameRoomService.setActivePlayer(activePlayer);
  //   } else {
  //     opponent.attributes.currentHp--;
  //     _opponentCtrl.add(opponent);
  //   }
  // }

  void onAttackFailWithArmor(int damage) {
    if (isAttacker(activePlayer)) {
      activePlayer.attributes.currentHp =
          (activePlayer.attributes.currentHp - damage).clamp(0, 9999);
      _activePlayerInCombatCtrl.add(activePlayer);
    } else {
      opponent.attributes.currentHp = (opponent.attributes.currentHp - damage)
          .clamp(0, 9999);
      _opponentCtrl.add(opponent);
    }
  }

  onAttackValues(CombatResultDetails combatResultDetails) {
    canAttackOrEvade = false;
    attackResult = combatResultDetails.attackValues;
    defenseResult = combatResultDetails.defenseValues;

    _canAttackOrEvadeCtrl.add(canAttackOrEvade);
    // _activePlayerCtrl.add(activePlayer);
    // _opponentCtrl.add(opponent);

    _combatResultsDetailsCtrl.add(combatResultDetails);
  }

  isCurrentPlayer(Player player) {
    return socket.id == player.id;
  }

  setTurnMessage() {
    turnMessage = isCurrentTurn()
        ? "C'est votre tour"
        : "C'est le tour de votre adversaire";
    _turnMessageCtrl.add(turnMessage!);
  }
}

// import { Injectable } from "@angular/core";
// import { MatDialog } from "@angular/material/dialog";
// import { TemporaryDialogComponent } from "@app/components/temporary-dialog/temporary-dialog.component";
// import {
//     ATTACK_TIME,
//     DialogMessages,
//     DialogTitle,
//     INFO_DIALOG_TIME,
// } from "@app/constants";
// import { TempDialogData } from "@app/interfaces/temp-dialog-data";
// import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
// import {
//     CombatPlayers,
//     CombatResult,
//     CombatResultDetails,
// } from "@common/interfaces/combat-info";
// import { Player } from "@common/interfaces/player";
// import { ServerToClientEvent } from "@common/socket.events";
// import { TranslateService } from "@ngx-translate/core";
// import { BehaviorSubject } from "rxjs";
// @Injectable({
//     providedIn: "root",
// })
// export class CombatService {
//     /* eslint-disable @typescript-eslint/member-ordering */
//     private combatTurnTimeSource = new BehaviorSubject<number>(ATTACK_TIME);
//     combatTurnTime$ = this.combatTurnTimeSource.asObservable();

//     activePlayer: Player;
//     opponent: Player;
//     attacker: Player;
//     defender: Player;
//     combatStatus: string = "";
//     turnMessage: string;
//     activePlayerResult: CombatResult;
//     opponentResult: CombatResult;
//     isInCombat: boolean = false;
//     evasionsActivePlayer: number[];
//     evasionsOpponent: number[];
//     canAttackOrEvade: boolean = false;

//     private attackResult: CombatResult;
//     private defenseResult: CombatResult;

//     constructor(
//         private socketCommunicationService: SocketCommunicationService,
//         private dialog: MatDialog,
//         private translateService: TranslateService
//     ) {
//         this.activePlayerResult = { total: 0, diceValue: 1 };
//         this.opponentResult = { total: 0, diceValue: 1 };
//     }

//     initializeCombat(
//         combatPlayers: CombatPlayers,
//         isActivePlayerAttacker: boolean
//     ) {
//         this.activePlayer = isActivePlayerAttacker
//             ? combatPlayers.attacker
//             : combatPlayers.defender;
//         this.opponent = isActivePlayerAttacker
//             ? combatPlayers.defender
//             : combatPlayers.attacker;
//         this.attacker = combatPlayers.attacker;
//         this.defender = combatPlayers.defender;
//         this.isInCombat = true;
//         this.combatStatus = "";
//         this.canAttackOrEvade = true;
//         this.evasionsActivePlayer = new Array(2).fill(1);
//         this.evasionsOpponent = new Array(2).fill(1);
//         this.setTurnMessage();
//     }

//     initSocketListeners() {
//         this.socketCommunicationService.on(
//             ServerToClientEvent.CombatTime,
//             (timeRemaining: number) => {
//                 this.combatTurnTimeSource.next(timeRemaining);
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.AttackValues,
//             (combatResultDetails: CombatResultDetails) => {
//                 this.onAttackValues(combatResultDetails);
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.AttackSuccess,
//             (player: Player) => {
//                 this.onAttackSuccess(player);
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.AttackFail,
//             (data: { attacker: Player; shouldDamageSelf: boolean }) => {
//                 this.combatStatus = this.translateService.instant('GAME.LOGS.ATTACK_FAIL', { playerName: data.attacker?.name});
//                 if (data.shouldDamageSelf) {
//                     this.onAttackFailWithArmor();
//                 }
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.EvasionSuccess,
//             (data: { listPlayers: Player[]; player: Player }) => {
//                 this.onEvasion(data.player);
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.EvasionFail,
//             (player: Player) => {
//                 this.combatStatus = this.translateService.instant('GAME.LOGS.EVADE_COMBAT_FAIL', { playerName: player?.name});
//                 const evasionsLeft = this.isAttacker(this.activePlayer)
//                     ? this.evasionsActivePlayer
//                     : this.evasionsOpponent;
//                 evasionsLeft.pop();
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.CombatTurnEnded,
//             (data: { combatPlayers: CombatPlayers; failEvasion: boolean }) => {
//                 this.onCombatTurnEnded(data.combatPlayers, data.failEvasion);
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.DefaultCombatWin,
//             () => {
//                 this.onPlayerDisconnected();
//                 this.isInCombat = false;
//             }
//         );

//         this.socketCommunicationService.on(
//             ServerToClientEvent.UpdateStats,
//             (combatPlayers: CombatPlayers) => {
//                 if (this.isAttacker(this.activePlayer)) {
//                     this.activePlayer.attributes.attack =
//                         combatPlayers.attacker.attributes.attack;
//                     this.opponent.attributes.defense =
//                         combatPlayers.defender.attributes.defense;
//                 } else {
//                     this.activePlayer.attributes.defense =
//                         combatPlayers.defender.attributes.defense;
//                     this.opponent.attributes.attack =
//                         combatPlayers.attacker.attributes.attack;
//                 }
//             }
//         );
//     }

//     removeListeners() {
//         this.socketCommunicationService.off(ServerToClientEvent.CombatTime);
//         this.socketCommunicationService.off(ServerToClientEvent.AttackValues);
//         this.socketCommunicationService.off(ServerToClientEvent.AttackSuccess);
//         this.socketCommunicationService.off(ServerToClientEvent.AttackFail);
//         this.socketCommunicationService.off(ServerToClientEvent.EvasionFail);
//         this.socketCommunicationService.off(
//             ServerToClientEvent.CombatTurnEnded
//         );
//         this.socketCommunicationService.off(
//             ServerToClientEvent.DefaultCombatWin
//         );
//     }

//     evasionLeft() {
//         const evasionsLeft = this.isAttacker(this.activePlayer)
//             ? this.evasionsActivePlayer
//             : this.evasionsOpponent;
//         return evasionsLeft.length > 0;
//     }

// onPlayerDisconnected() {
//   this.dialog.open(TemporaryDialogComponent, {
//     disableClose: true,
//     data: {
//       title: DialogTitle.DefaultFightWin,
//       message: this.translateService.instant(DialogMessages.DefaultFightWin),
//       duration: INFO_DIALOG_TIME,
//     },
//   });
// }

//     onCombatEnd(winner: Player) {
//         if (this.isInCombat) {
//             this.openTempDialog({
//                 title: this.translateService.instant(DialogTitle.EndFight),
//                 message: this.translateService.instant(
//                     DialogMessages.EndFight,
//                     { winner: winner?.name }
//                 ),
//                 duration: INFO_DIALOG_TIME,
//             }).subscribe(() => {
//                 this.isInCombat = false;
//             });
//         }
//     }

//     onCombatTurnEnded(combatPlayers: CombatPlayers, failEvasion: boolean) {
//         if (!failEvasion) {
//             this.activePlayerResult = this.determineStats(this.activePlayer);
//             this.opponentResult = this.determineStats(this.opponent);
//         }
//         this.canAttackOrEvade = true;
//         this.attacker = combatPlayers.attacker;
//         this.defender = combatPlayers.defender;
//         this.setTurnMessage();
//     }

//     onEvasion(player: Player) {
//         this.openTempDialog({
//             title: this.translateService.instant(DialogTitle.SuccessEvasion),
//             message: this.translateService.instant('GAME.LOGS.EVADE_COMBAT_SUCCESS', { playerName: player?.name}),
//             duration: INFO_DIALOG_TIME,
//         }).subscribe(() => {
//             this.isInCombat = false;
//         });
//     }

//     onAttackSuccess(player: Player) {
//         if (this.isAttacker(this.activePlayer)) {
//             this.opponent.attributes.currentHp--;
//         } else {
//             this.activePlayer.attributes.currentHp--;
//         }
//         this.combatStatus = this.translateService.instant('GAME.LOGS.ATTACK_SUCCESS', { playerName: player?.name});
//     }

//     onAttackFailWithArmor() {
//         if (this.isAttacker(this.activePlayer)) {
//             this.activePlayer.attributes.currentHp--;
//         } else {
//             this.opponent.attributes.currentHp--;
//         }
//     }

//     onAttackValues(combatResultDetails: CombatResultDetails) {
//         this.canAttackOrEvade = false;
//         this.attackResult = combatResultDetails.attackValues;
//         this.defenseResult = combatResultDetails.defenseValues;
//     }

//     openTempDialog(dialogData: TempDialogData) {
//         const dialogRef = this.dialog.open(TemporaryDialogComponent, {
//             disableClose: true,
//             data: dialogData,
//         });
//         return dialogRef.afterClosed();
//     }

//     resetPlayerHp(player1: Player, player2: Player) {
//         player1.attributes.currentHp = player1.attributes.totalHp;
//         player2.attributes.currentHp = player2.attributes.totalHp;
//     }

//     determineStats(player: Player) {
//         return this.isAttacker(player) ? this.attackResult : this.defenseResult;
//     }

//     isAttacker(player: Player) {
//         return this.attacker && player.id === this.attacker.id;
//     }

//     isCurrentTurn() {
//         return this.socketCommunicationService.socket.id === this.attacker.id;
//     }

//     isCurrentPlayer(player: Player) {
//         return this.socketCommunicationService.socket.id === player.id;
//     }

//     setTurnMessage() {
//         this.turnMessage = this.isCurrentTurn()
//             ? this.translateService.instant("GAME.COMBAT.YOUR_TURN_START")
//             : this.translateService.instant("GAME.COMBAT.OPPONENT_TURN_START");
//     }
// }
