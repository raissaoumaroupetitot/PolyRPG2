import { IMessage } from "@app/interfaces/message.interface";
import { CombatService } from "@app/services/combat/combat.service";
import { GameService } from "@app/services/game/game.service";
import { MessageService } from "@app/services/message/message.service";
import { RoomService } from "@app/services/room/room.service";
import { UserService } from "@app/services/user/user.service";
import {
    PrivateRoomService,
    CreatePrivateRoomDto,
    InviteMemberDto,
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
    async handleCreatePrivateRoom(
        client: Socket,
        createRoomDto: CreatePrivateRoomDto
    ) {
        try {
            const room = await this.privateRoomService.createPrivateRoom(
                createRoomDto
            );

            client.join(`private:${room.roomId}`);

            client.emit(ServerToClientEvent.PrivateRoomCreated, room);

            this.logger.log(
                `Private room ${room.roomId} created by ${createRoomDto.ownerId}`
            );
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Erreur lors de la création: ${error.message}`
            );
        }
    }

    @SubscribeMessage(ClientToServerEvent.JoinPrivateRoom)
    async handleJoinPrivateRoom(
        client: Socket,
        { roomId, userId }: { roomId: string; userId: string }
    ) {
        try {
            const hasAccess = await this.privateRoomService.hasAccess(
                roomId,
                userId
            );

            if (!hasAccess) {
                client.emit(
                    ServerToClientEvent.ErrorMessage,
                    "Accès refusé à cette salle privée"
                );
                return;
            }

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

    @SubscribeMessage(ClientToServerEvent.InviteToPrivateRoom)
    async handleInviteToPrivateRoom(
        client: Socket,
        inviteDto: InviteMemberDto
    ) {
        try {
            const room = await this.privateRoomService.inviteMember(inviteDto);

            await this.privateRoomService.notifyRoomMembers(
                this.server,
                inviteDto.roomId,
                ServerToClientEvent.PrivateRoomInvitation,
                {
                    room,
                    newMember: {
                        userId: inviteDto.userId,
                        username: inviteDto.username,
                    },
                }
            );

            this.server.emit(
                `user:${inviteDto.userId}:${ServerToClientEvent.PrivateRoomInvitation}`,
                room
            );

            this.logger.log(
                `User ${inviteDto.userId} invited to private room ${inviteDto.roomId}`
            );
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Erreur lors de l'invitation: ${error.message}`
            );
        }
    }

    @SubscribeMessage(ClientToServerEvent.RemoveFromPrivateRoom)
    async handleRemoveFromPrivateRoom(
        client: Socket,
        {
            roomId,
            userId,
            removedBy,
        }: { roomId: string; userId: string; removedBy: string }
    ) {
        try {
            const room = await this.privateRoomService.removeMember(
                roomId,
                userId,
                removedBy
            );

            const socketsInRoom = await this.server
                .in(`private:${roomId}`)
                .fetchSockets();
            socketsInRoom.forEach((socket) => {
                if (socket.data.userId === userId) {
                    socket.leave(`private:${roomId}`);
                    if (socket.data.privateRooms) {
                        socket.data.privateRooms =
                            socket.data.privateRooms.filter(
                                (id: string) => id !== roomId
                            );
                    }
                }
            });
            await this.privateRoomService.notifyRoomMembers(
                this.server,
                roomId,
                ServerToClientEvent.PrivateRoomMemberRemoved,
                { room, removedUserId: userId }
            );

            this.logger.log(
                `User ${userId} removed from private room ${roomId} by ${removedBy}`
            );
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Erreur lors de la suppression: ${error.message}`
            );
        }
    }

    @SubscribeMessage(ClientToServerEvent.GetUserPrivateRooms)
    async handleGetUserPrivateRooms(client: Socket, userId: string) {
        try {
            const rooms = await this.privateRoomService.getUserRooms(userId);
            client.emit(ServerToClientEvent.UserPrivateRooms, rooms);
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Erreur lors de la récupération: ${error.message}`
            );
        }
    }
    @SubscribeMessage(ClientToServerEvent.GetRoom)
    handleGetRoom(client: Socket) {
        const room = this.roomService.getRoom(client);
        this.server
            .to(room.roomId)
            .emit(ServerToClientEvent.ObtainRoomInfo, room);
    }

    @SubscribeMessage(ClientToServerEvent.GetAllUsers)
    handleGetAllUsers(client: Socket) {
        this.friendService.getAllUsers(client);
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

    onModuleInit() {
        this.roomService.setServer(this.server);
    }

    async handleConnection(client: Socket) {
        this.logger.log(`Client connected: ${client.id}`);

        // Authentifier le client avec Firebase
        const isAuthenticated = await this.authenticateSocket(client);
        if (!isAuthenticated) {
            this.logger.warn(`Client ${client.id} failed authentication`);
            client.emit(
                ServerToClientEvent.ErrorMessage,
                "Authentification échouée"
            );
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

    // Méthode pour authentifier une connexion socket avec Firebase
    private async authenticateSocket(socket: Socket): Promise<boolean> {
        try {
            // Récupérer le token depuis les headers ou query params
            const token =
                socket.handshake.auth?.token || socket.handshake.query?.token;

            if (!token) {
                this.logger.warn(`Socket ${socket.id}: Token manquant`);
                return false;
            }

            // Vérifier le token Firebase
            const decodedToken = await this.firebaseAdmin
                .auth()
                .verifyIdToken(token as string);

            // Récupérer les infos utilisateur depuis Firestore
            const userAccount = await this.userService.getUserAccount(
                decodedToken.uid
            );

            if (!userAccount) {
                this.logger.warn(
                    `Socket ${socket.id}: Utilisateur introuvable pour UID ${decodedToken.uid}`
                );
                return false;
            }

            // Stocker les infos dans socket.data pour usage ultérieur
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
