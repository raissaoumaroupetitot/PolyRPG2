import { IMessage } from "@app/interfaces/message.interface";
import { CombatService } from "@app/services/combat/combat.service";
import { GameService } from "@app/services/game/game.service";
import { MessageService } from "@app/services/message/message.service";
import { RoomService } from "@app/services/room/room.service";
import { UserService } from "@app/services/user/user.service";
import {
    PrivateRoomService,
    CreatePrivateRoomDto,
    JoinPrivateRoomDto,
} from "@app/services/private-room/private-room.service";
import { Game } from "@common/interfaces/game";
import { Avatar, Behavior, Player, Position } from "@common/interfaces/player";
import { ActionData } from "@common/interfaces/socket-data.interface";
import {
    ClientToServerEvent,
    ServerToClientEvent,
} from "@common/socket.events";
import { Injectable, Logger, OnModuleInit, Inject } from "@nestjs/common";
import {
    OnGatewayConnection,
    OnGatewayDisconnect,
    SubscribeMessage,
    WebSocketGateway,
    WebSocketServer,
} from "@nestjs/websockets";
import { Server, Socket } from "socket.io";
import * as admin from "firebase-admin";
import { GameAvailability, Room } from "@common/interfaces/room";
import { FriendService } from "@app/services/friend/friend.service";
import { ConnectedSocket, MessageBody } from "@nestjs/websockets/decorators";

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
        private privateRoomService: PrivateRoomService,
        private userService: UserService,
        private friendService: FriendService,
        @Inject("FIREBASE_ADMIN") private readonly firebaseAdmin: typeof admin
    ) {}

    @SubscribeMessage(ClientToServerEvent.CreateRoom)
    handleCreateRoom(
        client: Socket,
        roomData: { game: Game; gameAvailability: GameAvailability }
    ): void {
        const room = this.roomService.createRoom(
            client,
            roomData.game,
            roomData.gameAvailability
        );
        client.emit(ServerToClientEvent.RoomCreated, room);
        this.logger.log(`Room ${room.roomId} created by admin: ${client.id}`);
    }

    @SubscribeMessage(ClientToServerEvent.JoinRoom)
    async handleJoinRoom(client: Socket, roomId: string): Promise<void> {
        try {
            const room = this.roomService.getRoom({
                data: { roomCode: roomId },
            } as Socket);
            if (!room) {
                client.emit(ServerToClientEvent.JoinError, "roomNotFound");
                return;
            }

            // Check if room is friends-only
            if (room.gameAvailability === GameAvailability.FriendsOnly) {
                const canJoin = await this.checkFriendsOnlyAccess(client, room);
                if (!canJoin) {
                    client.emit(
                        ServerToClientEvent.JoinError,
                        "friendsOnlyAccess"
                    );
                    return;
                }
            }

            this.gameService.handleJoinGame(client, roomId);
            this.logger.debug(`client ${client.id} joined room ${roomId}`);
        } catch (error) {
            client.emit(ServerToClientEvent.JoinError, "serverError");
            this.logger.error(`Error joining room: ${error.message}`);
        }
    }

    private async checkFriendsOnlyAccess(
        client: Socket,
        room: Room
    ): Promise<boolean> {
        try {
            // Admin can always join their own room
            if (room.adminId === client.id) {
                return true;
            }

            // Get admin's socket to access their userId
            const adminSocket = this.server.sockets.sockets.get(room.adminId);
            if (!adminSocket || !adminSocket.data.userId) {
                return false;
            }

            // Get joining user's userId
            const joiningUserId = client.data.userId;
            if (!joiningUserId) {
                return false;
            }

            // Get admin's friends list
            const adminFriends = await this.userService.getFriends(
                adminSocket.data.userId
            );

            // Check if joining user is in admin's friends list
            return adminFriends.some((friend) => friend.uid === joiningUserId);
        } catch (error) {
            this.logger.error(
                `Error checking friends-only access: ${error.message}`
            );
            return false;
        }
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
        await this.messageService.onMessageReceived(
            client,
            this.server,
            message
        );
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

  @SubscribeMessage(ClientToServerEvent.CreatePrivateRoom)
  async handleCreatePrivateRoom(client: Socket, { name }: { name: string }) {
    try {
      if (!this.isAuthenticated(client)) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Authentification requise');
        return;
      }

      const userId = this.getUserId(client);
      const username = this.getUsername(client);

      if (!userId || !username) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const createRoomDto: CreatePrivateRoomDto = {
        name,
        ownerId: userId,
        ownerUsername: username
      };

      const room = await this.privateRoomService.createPrivateRoom(createRoomDto);

      client.join(`private:${room.roomId}`);

      client.emit(ServerToClientEvent.PrivateRoomCreated, room);

      this.logger.log(`Private room ${room.roomId} created by ${userId}`);
    } catch (error) {
      client.emit(ServerToClientEvent.ErrorMessage, `Erreur lors de la création: ${error.message}`);
    }

  }
  
    @SubscribeMessage(ClientToServerEvent.JoinPrivateRoom)
    async handleJoinPrivateRoom(
        client: Socket,
        { roomId }: { roomId: string }
    ) {
        try {
            if (!this.isAuthenticated(client)) {
                client.emit(
                    ServerToClientEvent.ErrorMessage,
                    "Authentification requise"
                );
                return;
            }

      const userId = this.getUserId(client);
      const username = this.getUsername(client);

      if (!userId || !username) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const joinDto: JoinPrivateRoomDto = {
        roomId,
        userId,
        username
      };

      const room = await this.privateRoomService.joinRoom(joinDto);

      client.join(`private:${roomId}`);

      if (!client.data.privateRooms) {
        client.data.privateRooms = [];
      }
      if (!client.data.privateRooms.includes(roomId)) {
        client.data.privateRooms.push(roomId);
      }

      await this.privateRoomService.notifyRoomMembers(
        this.server,
        roomId,
        ServerToClientEvent.PrivateRoomUpdated,
        { room, newMember: { userId, username } },
        userId
      );

      client.emit(ServerToClientEvent.PrivateRoomUpdated, room);

            client.join(`private:${roomId}`);

            if (!client.data.privateRooms) {
                client.data.privateRooms = [];
            }
            if (!client.data.privateRooms.includes(roomId)) {
                client.data.privateRooms.push(roomId);
            }
            client.data.userId = userId;

            this.logger.log(`User ${userId} joined private room ${roomId}`);
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Erreur lors de la connexion: ${error.message}`
            );
        }
    }

  @SubscribeMessage(ClientToServerEvent.GetUserPrivateRooms)
  async handleGetUserPrivateRooms(client: Socket) {
    try {
      if (!this.isAuthenticated(client)) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Authentification requise');
        return;
      }

      const userId = this.getUserId(client);
      if (!userId) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const rooms = await this.privateRoomService.getUserRooms(userId);
      client.emit(ServerToClientEvent.UserPrivateRooms, rooms);
    } catch (error) {
      client.emit(ServerToClientEvent.ErrorMessage, `Erreur lors de la récupération: ${error.message}`);
    }
  }

  @SubscribeMessage(ClientToServerEvent.GetAllPrivateRooms)
  async handleGetAllPrivateRooms(client: Socket) {
    try {
      if (!this.isAuthenticated(client)) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Authentification requise');
        return;
      }

      const userId = this.getUserId(client);
      if (!userId) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const rooms = await this.privateRoomService.getAllAvailableRooms(userId);
      client.emit(ServerToClientEvent.AllPrivateRooms, rooms);
    } catch (error) {
      client.emit(ServerToClientEvent.ErrorMessage, `Erreur lors de la récupération: ${error.message}`);
    }
  }

  @SubscribeMessage(ClientToServerEvent.LeavePrivateRoom)
  async handleLeavePrivateRoom(client: Socket, { roomId }: { roomId: string }) {
    try {
      if (!this.isAuthenticated(client)) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Authentification requise');
        return;
      }

      const userId = this.getUserId(client);
      if (!userId) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const room = await this.privateRoomService.leaveRoom(roomId, userId);

      client.leave(`private:${roomId}`);

      if (client.data.privateRooms) {
        client.data.privateRooms = client.data.privateRooms.filter((id: string) => id !== roomId);
      }

      if (!room.isActive) {
        await this.privateRoomService.notifyRoomMembers(
          this.server,
          roomId,
          ServerToClientEvent.PrivateRoomDeleted,
          { roomId }
        );

        const socketsInRoom = await this.server.in(`private:${roomId}`).fetchSockets();
        socketsInRoom.forEach(socket => {
          socket.leave(`private:${roomId}`);
          if (socket.data.privateRooms) {
            socket.data.privateRooms = socket.data.privateRooms.filter((id: string) => id !== roomId);
          }
        });
      } else {
        await this.privateRoomService.notifyRoomMembers(
          this.server,
          roomId,
          ServerToClientEvent.PrivateRoomUpdated,
          { room, leftUserId: userId }
        );
      }

      client.emit(ServerToClientEvent.PrivateRoomLeft, { roomId, deleted: !room.isActive });

      this.logger.log(`User ${userId} left private room ${roomId}`);
    } catch (error) {
      client.emit(ServerToClientEvent.ErrorMessage, `Erreur lors de la sortie: ${error.message}`);
    }
  }

  @SubscribeMessage(ClientToServerEvent.DeletePrivateRoom)
  async handleDeletePrivateRoom(client: Socket, { roomId }: { roomId: string }) {
    try {
      if (!this.isAuthenticated(client)) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Authentification requise');
        return;
      }

      const userId = this.getUserId(client);
      if (!userId) {
        client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
        return;
      }

      const success = await this.privateRoomService.deleteRoom(roomId, userId);

      if (success) {
        await this.privateRoomService.notifyRoomMembers(
          this.server,
          roomId,
          ServerToClientEvent.PrivateRoomDeleted,
          { roomId }
        );

        const socketsInRoom = await this.server.in(`private:${roomId}`).fetchSockets();
        socketsInRoom.forEach(socket => {
          socket.leave(`private:${roomId}`);
          if (socket.data.privateRooms) {
            socket.data.privateRooms = socket.data.privateRooms.filter((id: string) => id !== roomId);
          }
        });

        client.emit(ServerToClientEvent.PrivateRoomDeleted, { roomId });
        this.logger.log(`Private room ${roomId} deleted by ${userId}`);
      }
    } catch (error) {
      client.emit(ServerToClientEvent.ErrorMessage, `Erreur lors de la suppression: ${error.message}`);
    }
  }
  @SubscribeMessage(ClientToServerEvent.GetRoom)
  handleGetRoom(client: Socket) {
    const room = this.roomService.getRoom(client);
    this.server.to(room.roomId).emit(ServerToClientEvent.ObtainRoomInfo, room);
  }


    @SubscribeMessage(ClientToServerEvent.GetAllUsers)
    handleGetAllUsers(client: Socket) {
        const uid = this.getUserId(client);
        this.friendService.getAllUsers(client, uid);
    }

    @SubscribeMessage(ClientToServerEvent.SendFriendRequest)
    handleSendFriendRequest(
        client: Socket,
        { receiverUid }: { receiverUid: string }
    ) {
        this.friendService.sendFriendRequest(client, this.server, receiverUid);
    }

    @SubscribeMessage(ClientToServerEvent.AcceptFriendRequest)
    handleAcceptFriendRequest(
        client: Socket,
        { requesterUid }: { requesterUid: string }
    ) {
        this.friendService.acceptFriendRequest(client, this.server, requesterUid);
    }

    @SubscribeMessage(ClientToServerEvent.RejectFriendRequest)
    handleRejectFriendRequest(
        client: Socket,
        { requesterUid }: { requesterUid: string }
    ) {
        this.friendService.rejectFriendRequest(client, this.server, requesterUid);
    }

    @SubscribeMessage(ClientToServerEvent.GetFriendRequests)
    handleGetFriendRequests(client: Socket) {
        this.friendService.getFriendRequests(client);
    }

    @SubscribeMessage(ClientToServerEvent.GetFriends)
    handleGetFriends(client: Socket) {
        this.friendService.getFriends(client);
    }

    @SubscribeMessage(ClientToServerEvent.RemoveFriend)
    handleRemoveFriend(
        client: Socket,
        { friendUid }: { friendUid: string }
    ) {
        this.friendService.removeFriend(client, this.server, friendUid);
    }

    @SubscribeMessage(ClientToServerEvent.SearchUsers)
    handleSearchUsers(
        client: Socket,
        { username }: { username: string }
    ) {
        this.friendService.searchUsers(client, username);
    }

    @SubscribeMessage(ClientToServerEvent.GetAdminFriends)
    handleGetAdminFriends(client: Socket, roomId: string) {
        this.friendService.getAdminFriends(client, this.server, roomId);
    }

    @SubscribeMessage(ClientToServerEvent.BlockUser)
    async handleBlockUser(
      client: Socket,
      data: { blockedUid: string }
    ) {
      try {
        const userId = this.getUserId(client);
        
        if (!userId) {
          throw new Error("User not authenticated");
        }
        
        if (!data?.blockedUid) {
          throw new Error("Blocked user ID is required");
        }

        await this.userService.blockUser(userId, data.blockedUid);
        
        // Notifier le client que l'utilisateur a été bloqué
        client.emit(ServerToClientEvent.UserBlocked, {
          blockedUid: data.blockedUid,
          result: { success: true }
        });

        // Notifier l'utilisateur bloqué s'il est connecté
        const blockedUserSocket = this.getSocketByUid(data.blockedUid);
        if (blockedUserSocket) {
          blockedUserSocket.emit(ServerToClientEvent.BlockedByUser, {
            blockerUid: userId
          });
          
          // NOUVEAU: Rafraîchir automatiquement la liste d'amis de l'utilisateur bloqué
          const blockedUserFriends = await this.userService.getFriends(data.blockedUid);
          blockedUserSocket.emit(ServerToClientEvent.Friends, blockedUserFriends);
        }

        // Rafraîchir les listes d'amis du bloqueur
        const friends = await this.userService.getFriends(userId);
        client.emit(ServerToClientEvent.Friends, friends);

      } catch (error) {
        client.emit(ServerToClientEvent.ErrorMessage, error.message);
      }
    }

    @SubscribeMessage(ClientToServerEvent.UnblockUser)
    async handleUnblockUser(
      client: Socket,
      data: { blockedUid: string }
    ) {
      try {
        const uid = this.getUserId(client);
        
        await this.userService.unblockUser(uid, data.blockedUid);
        
        client.emit(ServerToClientEvent.UserUnblocked, {
          blockedUid: data.blockedUid,
          result: { success: true }
        });

      } catch (error) {
        client.emit(ServerToClientEvent.ErrorMessage, error.message);
      }
    }

    @SubscribeMessage(ClientToServerEvent.GetBlockedUsers)
    async handleGetBlockedUsers(@ConnectedSocket() client: Socket) {
      try {
        const uid = this.getUserId(client);
        const blockedUsers = await this.userService.getBlockedUsers(uid);
        
        client.emit(ServerToClientEvent.BlockedUsers, blockedUsers);
      } catch (error) {
        client.emit(ServerToClientEvent.ErrorMessage, error.message);
      }
    }

    // Modifier le handler GetAllUsers existant
    // @SubscribeMessage(ClientToServerEvent.GetAllUsers)
    // async handleGetAllUsers(@ConnectedSocket() client: Socket) {
    //   try {
    //     const uid = client.data.uid;
    //     const users = await this.userService.getAllUsers(uid);
        
    //     client.emit(ServerToClientEvent.AllUsers, users);
    //   } catch (error) {
    //     client.emit(ServerToClientEvent.ErrorMessage, error.message);
    //   }
    // }

    // Méthode helper pour trouver le socket d'un utilisateur
    private getSocketByUid(uid: string): Socket | undefined {
      const sockets = this.server.sockets.sockets;
      for (const [_, socket] of sockets) {
        if (socket.data.uid === uid) {
          return socket;
        }
      }
      return undefined;
    }
    
    onModuleInit() {
        this.roomService.setServer(this.server);
    }

  async handleConnection(client: Socket) {
    this.logger.log(`Client connected: ${client.id}`);

    const isAuthenticated = await this.authenticateSocket(client);
    if (!isAuthenticated) {
      this.logger.warn(`Client ${client.id} failed authentication`);
      client.emit(ServerToClientEvent.ErrorMessage, "Authentification échouée");
      client.disconnect();
      return;
    }

    this.logger.log(
      `Client ${client.id} authenticated as ${client.data.username}`
    );
  }

    handleDisconnect(client: Socket) {
        const room = this.roomService.getRoom(client);
        if (this.isAuthenticated(client)) {
            this.userService.removeActiveUser(client.data.userId);
        }
        if (!room) {
            this.logger.log(
                `Client disconnected but was not in a room: ${client.id}`
            );
            return;
        }
        this.combatService.handleDisconnectedPlayer(client, room);
        this.logger.log(`Client disconnected: ${client.id}`);
    }

    private async authenticateSocket(socket: Socket): Promise<boolean> {
        try {
            const token =
                socket.handshake.auth?.token || socket.handshake.query?.token;

            if (!token) {
                this.logger.warn(`Socket ${socket.id}: Token manquant`);
                return false;
            }

      const decodedToken = await this.firebaseAdmin.auth().verifyIdToken(token as string);

      const userAccount = await this.userService.getUserAccount(decodedToken.uid);

            if (!userAccount) {
                this.logger.warn(
                    `Socket ${socket.id}: Utilisateur introuvable pour UID ${decodedToken.uid}`
                );
                return false;
            }

            socket.data.userId = decodedToken.uid;
            socket.data.username = userAccount.username;
            socket.data.email = userAccount.email;
            socket.data.avatarURL = userAccount.avatarURL;
            socket.data.isAuthenticated = true;
            this.userService.addActiveUser(decodedToken.uid);
            return true;
        } catch (error) {
            this.logger.error(
                `Socket ${socket.id}: Authentification échouée - ${error.message}`
            );
            return false;
        }
    }

    // Helper pour vérifier si un socket est authentifié
    private isAuthenticated(socket: Socket): boolean {
        return socket.data?.isAuthenticated === true;
    }

    // Helper pour récupérer l'UID utilisateur
    private getUserId(socket: Socket): string | null {
        return socket.data?.userId || null;
    }

    // Helper pour récupérer le nom d'utilisateur
    private getUsername(socket: Socket): string | null {
        return socket.data?.username || null;
    }
}
