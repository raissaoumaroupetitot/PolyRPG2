import { IMessage } from "@app/interfaces/message.interface";
import { CombatService } from "@app/services/combat/combat.service";
import { GameService } from "@app/services/game/game.service";
import { MessageService } from "@app/services/message/message.service";
import { RoomService } from "@app/services/room/room.service";
import { UserService } from "@app/services/user/user.service";
import { Game } from "@common/interfaces/game";
import { Avatar, Behavior, Player, Position } from "@common/interfaces/player";
import { ActionData } from "@common/interfaces/socket-data.interface";
import {
  ClientToServerEvent,
  ServerToClientEvent,
} from "@common/socket.events";
import { Injectable, Logger, OnModuleInit } from "@nestjs/common";
import {
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from "@nestjs/websockets";
import { Server, Socket } from "socket.io";

@WebSocketGateway({ cors: { origin: "*" } })
@Injectable()
export class SocketGateway
  implements OnGatewayConnection, OnGatewayDisconnect, OnModuleInit
{
  @WebSocketServer()
  private server: Server;

  constructor(
    private roomService: RoomService,
    private logger: Logger,
    private messageService: MessageService,
    private combatService: CombatService,
    private gameService: GameService,
    private userService: UserService
  ) {}

  @SubscribeMessage(ClientToServerEvent.CreateRoom)
  handleCreateRoom(client: Socket, game: Game): void {
    const room = this.roomService.createRoom(client, game);
    client.emit(ServerToClientEvent.RoomCreated, room);
    this.logger.log(`Room ${room.roomId} created by admin: ${client.id}`);
  }

  @SubscribeMessage(ClientToServerEvent.JoinRoom)
  handleJoinRoom(client: Socket, roomId: string): void {
    this.gameService.handleJoinGame(client, roomId);
    this.logger.debug(`client ${client.id} joined room ${roomId}`);
  }

  @SubscribeMessage(ClientToServerEvent.LeaveRoom)
  handleLeaveRoom(client: Socket, roomId: string): void {
    this.logger.debug(`client ${client.id} left room ${roomId}`);
    this.gameService.leavePlayerFromGame(roomId, client);
  }

  @SubscribeMessage(ClientToServerEvent.ChangeLockRoom)
  handleLockRoom(client: Socket, isLocked: boolean) {
    const roomId = this.roomService.getRoomId(client);
    this.gameService.toggleLockRoom(roomId, isLocked);
  }

  @SubscribeMessage(ClientToServerEvent.IsLocked)
  handleIsRoomLocked(client: Socket) {
    const room = this.roomService.getRoom(client);
    client.emit(ServerToClientEvent.IsRoomLocked, room.isLocked);
  }

  @SubscribeMessage(ClientToServerEvent.CreatePlayer)
  handleCreatePlayer(client: Socket, player: Player) {
    const room = this.roomService.getRoom(client);
    this.gameService.handleCreatePlayer(room, player, client);
    this.logger.debug(
      `Player created with client ${client.id} in room ${room.roomId}`
    );
  }

  @SubscribeMessage(ClientToServerEvent.CreateBot)
  handleCreateBot(client: Socket, behavior: Behavior) {
    this.gameService.createBot(behavior, client);
  }

  @SubscribeMessage(ClientToServerEvent.SelectCharacter)
  handleSelectCharacter(client: Socket, avatar: Avatar) {
    const room = this.roomService.getRoom(client);
    this.gameService.selectedAvatar(room, avatar, client);
  }

  @SubscribeMessage(ClientToServerEvent.KickPlayer)
  handleKickPlayer(client: Socket, playerId: string) {
    this.gameService.onKickPlayer(client, playerId);
    this.logger.debug(`client ${playerId} was kicked out of room`);
  }

  @SubscribeMessage(ClientToServerEvent.KickBot)
  handleKickBot(client: Socket, botId: string) {
    this.gameService.onKickBot(client, botId);
    this.logger.debug(`bot ${botId} was kicked out of room`);
  }

  @SubscribeMessage(ClientToServerEvent.StartGame)
  handleStartGame(client: Socket) {
    this.gameService.onStartGame(client);
  }

  @SubscribeMessage(ClientToServerEvent.FindPath)
  handleFindPath(client: Socket, destination: Position) {
    const room = this.roomService.getRoom(client);
    const activePlayer = this.gameService.getActivePlayer(room);
    const path = room.navigation.findFastestPath(
      activePlayer,
      destination,
      room
    );
    this.server.to(room.roomId).emit(ServerToClientEvent.PathFound, path);
  }

  @SubscribeMessage(ClientToServerEvent.AttackPlayer)
  handleAttackPlayer(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.combatService.attackPlayer(room);
  }

  @SubscribeMessage(ClientToServerEvent.ItemSwapped)
  handleItemSwapped(
    client: Socket,
    { inventoryToUndo, newInventory, droppedItem }
  ) {
    this.gameService.startItemSwap({
      server: this.server,
      client,
      oldInventory: inventoryToUndo,
      modifiedInventory: newInventory,
      droppedItem,
    });
  }

  @SubscribeMessage(ClientToServerEvent.EvadeCombat)
  handleEvadeCombat(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.combatService.evadingPlayer(room);
  }

  @SubscribeMessage(ClientToServerEvent.EndTurn)
  handleEndTurn(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.gameService.onTurnEnded(room);
    this.logger.debug(`client ${client.id} turn is over`);
  }

  @SubscribeMessage(ClientToServerEvent.StartTurn)
  handleBeforeStartTurn(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.gameService.onStartTurn(room);
  }

  @SubscribeMessage(ClientToServerEvent.SendMessage)
  async handleMessage(client: Socket, message: IMessage): Promise<void> {
    await this.messageService.onMessageReceived(client, this.server, message);
  }

  @SubscribeMessage(ClientToServerEvent.DebugMode)
  handleDebugMode(client: Socket, debugMode: boolean) {
    this.gameService.handleDebugMode(debugMode, client);
  }

  @SubscribeMessage(ClientToServerEvent.PlayerNavigation)
  handlePlayerNavigation(client: Socket, path: Position[]) {
    const room = this.roomService.getRoom(client);
    this.gameService.processNavigation(room, path, client);
  }

  @SubscribeMessage(ClientToServerEvent.TeleportPlayer)
  handleTeleportPlayer(client: Socket, position: Position) {
    const room = this.roomService.getRoom(client);
    this.gameService.processTeleportation(room, position);
  }

  @SubscribeMessage(ClientToServerEvent.DoorAction)
  handleDoorAction(client: Socket, doorActionData: ActionData) {
    this.gameService.handleDoor(client, doorActionData);
  }

  @SubscribeMessage(ClientToServerEvent.CombatAction)
  handleCombatAction(client: Socket, combatActionData: ActionData) {
    const room = this.roomService.getRoom(client);
    this.combatService.startFight(room, combatActionData);
  }

  @SubscribeMessage(ClientToServerEvent.GetRoom)
  handleGetRoom(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.server.to(room.roomId).emit(ServerToClientEvent.ObtainRoomInfo, room);
  }

  @SubscribeMessage(ClientToServerEvent.SignIn)
  handleSignIn(client: Socket, uid: string,callback: any) {
    this.userService.signUserIn(client,uid, callback);
  }

  @SubscribeMessage(ClientToServerEvent.SignIn)
  handleSignOut(client: Socket, uid: string) {
    this.userService.signUserOut(uid);
  }

  onModuleInit() {
    this.roomService.setServer(this.server);
  }

  handleConnection(client: Socket) {
    this.logger.log(`Client connected: ${client.id}`);
  }

  handleDisconnect(client: Socket) {
    const room = this.roomService.getRoom(client);
    if (!room) {
      this.logger.log(
        `Client disconnected but was not in a room: ${client.id}`
      );
      return;
    }
    this.combatService.handleDisconnectedPlayer(client, room);
    this.logger.log(`Client disconnected: ${client.id}`);
  }
}
