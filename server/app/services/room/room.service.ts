import { Timer } from "@app/classes/timer/timer";
import { ACCESS_CODE_LENGTH, MAX_ACCESS_CODE_VALUE, PURCHASABLE_AVATARS } from "@app/constants";
import { GameTimers } from "@app/interfaces/game-timers";
import { defaultGlobalStats } from "@app/mocks/default-global-stats";
import { ChatService } from "@app/services/chat/chat.service";
import { UserService } from "@app/services/user/user.service";
import { DEFAULT_AVATARS } from "@common/avatars-info";
import { Game } from "@common/interfaces/game";
import { GameStatus, Room, GameAvailability } from "@common/interfaces/room";
import { ServerToClientEvent } from "@common/socket.events";
import { Injectable, Logger } from "@nestjs/common";
import { Server, Socket } from "socket.io";

export interface BlockStatus {
  isBlocked: boolean;
  hasBlockedUsers: string[];
}

export interface RoomAccessResult {
  allowed: boolean;
  errorType?: string;
  blockStatus?: BlockStatus;
}

@Injectable()
export class RoomService {
  private readonly logger = new Logger(RoomService.name);
  
  rooms = new Map<string, Room>();
  private gameTimers = new Map<string, GameTimers>();
  private adminList: string[] = [];
  private io: Server;

  constructor(
    private chatService: ChatService,
    private userService: UserService
  ) {}

  setServer(io: Server) {
    this.io = io;
  }

  getServer(): Server {
    if (!this.io) {
      throw new Error("Server is not initialized");
    }
    return this.io;
  }

  createRoom(socket: Socket, game: Game, gameAvailability: GameAvailability, entryFee: number): Room {
    const roomCode: string = this.getNewRoomCode();
    const ALL_AVATARS = [...DEFAULT_AVATARS, ...PURCHASABLE_AVATARS]
    const room: Room = {
      gameMap: game,
      roomId: roomCode,
      listPlayers: [],
      availableAvatars: ALL_AVATARS.map((avatar) => ({
        ...avatar,
        isTaken: false,
      })),
      adminId: socket.id,
      isLocked: false,
      gameStatus: GameStatus.Lobby,
      globalPostGameStats: defaultGlobalStats,
      gameAvailability: gameAvailability,
      entryFee: entryFee
    };
    this.logger.log("Entry Fee: " + entryFee);
    this.rooms.set(roomCode, room);
    this.setRoomTimers(roomCode);
    this.adminList.push(socket.id);
    socket.join(roomCode);
    socket.data.roomCode = roomCode;
    
    this.emitWaitingRoomsUpdate();
    
    return room;
  }

  isRoomActive(roomId: string): boolean {
    return this.rooms.has(roomId);
  }

  isPlayerAdmin(socket: Socket) {
    return this.adminList.includes(socket.id);
  }

  async checkRoomAccess(
    client: Socket,
    roomId: string,
    forceJoin: boolean = false
  ): Promise<RoomAccessResult> {
    const room = this.rooms.get(roomId);

    if (!room) {
      return { allowed: false, errorType: "roomNotFound" };
    }

    // Check friends-only access
    if (room.gameAvailability === GameAvailability.FriendsOnly) {
      const canJoin = await this.checkFriendsOnlyAccess(client, room);
      if (!canJoin) {
        return { allowed: false, errorType: "friendsOnlyAccess" };
      }
    }

    // Check blocking status
    const blockStatus = await this.checkBlockedStatus(client, room);

    if (blockStatus.isBlocked) {
      this.logger.debug(
        `Client ${client.id} cannot join room ${roomId} - blocked by player(s)`
      );
      return { allowed: false, errorType: "blockedByUserInRoom" };
    }

    if (blockStatus.hasBlockedUsers.length > 0 && !forceJoin) {
      this.logger.debug(
        `Client ${client.id} notified of blocked users in room ${roomId}`
      );
      return { 
        allowed: false, 
        errorType: "hasBlockedUsersInRoom",
        blockStatus 
      };
    }

    return { allowed: true };
  }

  /**
   * Check if the joining user is blocked by anyone in the room
   * or if the joining user has blocked anyone in the room
   */
  async checkBlockedStatus(
    client: Socket,
    room: Room
  ): Promise<BlockStatus> {
    try {
      const joiningUserId = client.data.userId;
      if (!joiningUserId) {
        return { isBlocked: false, hasBlockedUsers: [] };
      }

      const playersInRoom = await this.getPlayersInRoom(room);

      // Check if joining user is blocked by someone in the room
      const isBlockedPromises = playersInRoom.map(async (playerId) => {
        const playerSocket = this.io.sockets.sockets.get(playerId);
        if (!playerSocket || !playerSocket.data.userId) {
          return false;
        }

        const blockedUsers = await this.userService.getBlockedUsers(
          playerSocket.data.userId
        );
        return blockedUsers.some(user => user.uid === joiningUserId);
      });

      const blockResults = await Promise.all(isBlockedPromises);
      const isBlocked = blockResults.some(result => result === true);

      // Check if joining user has blocked anyone in the room
      const joiningUserBlocked = await this.userService.getBlockedUsers(joiningUserId);
      const blockedUsersInRoom = playersInRoom.filter(playerId => {
        const playerSocket = this.io.sockets.sockets.get(playerId);
        return playerSocket?.data.userId && 
              joiningUserBlocked.some(user => user.uid === playerSocket.data.userId);
      });

      return {
        isBlocked,
        hasBlockedUsers: blockedUsersInRoom
      };
    } catch (error) {
      this.logger.error(`Error checking blocked status: ${error.message}`);
      return { isBlocked: false, hasBlockedUsers: [] };
    }
  }

  /**
   * Check if a user is friends with the room admin (for friends-only rooms)
   */
  async checkFriendsOnlyAccess(
    client: Socket,
    room: Room
  ): Promise<boolean> {
    try {
      if (room.adminId === client.id) {
        return true;
      }

      const adminSocket = this.io.sockets.sockets.get(room.adminId);
      if (!adminSocket || !adminSocket.data.userId) {
        return false;
      }

      const joiningUserId = client.data.userId;
      if (!joiningUserId) {
        return false;
      }

      const adminFriends = await this.userService.getFriends(
        adminSocket.data.userId
      );

      return adminFriends.some((friend) => friend.uid === joiningUserId);
    } catch (error) {
      this.logger.error(
        `Error checking friends-only access: ${error.message}`
      );
      return false;
    }
  }

  /**
   * Get all player socket IDs in a room
   */
  async getPlayersInRoom(room: Room): Promise<string[]> {
    const socketsInRoom = await this.io.in(room.roomId).fetchSockets();
    return socketsInRoom.map(socket => socket.id);
  }

  leaveRoom(roomId: string, socket: Socket) {
    if (!socket) {
      return;
    }
    socket.leave(roomId);
    socket.data = { ...socket.data, roomCode: null, clickedAvatar: null };
  }

  removeAdmin(socket: Socket) {
    const index = this.adminList.indexOf(socket.id);
    if (index > -1) {
      this.adminList.splice(index, 1);
    }
  }

  deleteRoom(roomId: string, socket: Socket) {
    socket
      .to(roomId)
      .emit(
        ServerToClientEvent.RoomDeleted,
        'DIALOG.MESSAGE.CANCELED_MATCH'
      );
    if (this.isPlayerAdmin(socket)) {
      this.removeAdmin(socket);
    }
    this.cleanSocketsData(roomId);
    this.chatService.deleteMessagesByRoom(roomId);
    this.rooms.delete(roomId);
    this.io.in(roomId).socketsLeave(roomId);
    
    this.emitWaitingRoomsUpdate();
  }

  cleanSocketsData(roomId: string) {
    const socketsInRoom = this.io.sockets.adapter.rooms.get(roomId);
    socketsInRoom?.forEach((socketId) => {
      const socketInRoom = this.io.sockets.sockets.get(socketId);
      if (socketInRoom) {
        socketInRoom.data = {
          ...socketInRoom.data,
          roomCode: null,
          clickedRoom: null,
        };
      }
    });
  }

  getRoomId(client: Socket) {
    const roomCode = client.data?.roomCode;
    return this.isRoomActive(roomCode) ? roomCode : null;
  }

  getRoom(client: Socket) {
    const roomCode = this.getRoomId(client);
    return this.rooms.get(roomCode);
  }

  getRoomById(roomId: string): Room | undefined {
    return this.rooms.get(roomId);
  }

  getRoomMap(roomId: string): Game {
    return this.rooms.get(roomId).gameMap;
  }

  getTurnTimer(roomId: string) {
    return this.gameTimers.get(roomId).turnTimer;
  }

  getFightTimer(roomId: string) {
    return this.gameTimers.get(roomId).fightTimer;
  }

  joinRoom(socket: Socket, roomId: string) {
    if (!this.isRoomActive(roomId)) {
      return;
    }
    socket.join(roomId);
    socket.data.roomCode = roomId;
  }

  private setRoomTimers(roomId: string) {
    const timers: GameTimers = {
      turnTimer: new Timer(),
      fightTimer: new Timer(),
    };
    this.gameTimers.set(roomId, timers);
  }

  private generateRoomCode(): string {
    const code = Math.floor(Math.random() * MAX_ACCESS_CODE_VALUE);
    return code.toString().padStart(ACCESS_CODE_LENGTH, "0");
  }

  private getNewRoomCode(): string {
    let roomCode = this.generateRoomCode();
    while (this.isRoomActive(roomCode)) {
      roomCode = this.generateRoomCode();
    }
    return roomCode;
  }

  /**
   * Get all waiting rooms (rooms in Lobby status)
   * @returns Array of waiting rooms with basic information
   */
  getWaitingRooms(): Array<{
    roomId: string;
    gameName: string;
    gameImage: string;
    gameDescription: string;
    gameMode: string;
    gameDimension: number;
    playerCount: number;
    maxPlayers: number;
    gameAvailability: GameAvailability;
    adminId: string;
    entryFee: number;
    dropInEnabled: boolean;
  }> {
    const waitingRooms: Array<{
      roomId: string;
      gameName: string;
      gameImage: string;
      gameDescription: string;
      gameMode: string;
      gameDimension: number;
      playerCount: number;
      maxPlayers: number;
      gameAvailability: GameAvailability;
      adminId: string;
      entryFee: number;
      dropInEnabled: boolean;
    }> = [];

    this.rooms.forEach((room, roomId) => {
      // Only include rooms that are in Lobby status (waiting for players)
      if (room.gameStatus === GameStatus.Lobby) {
        waitingRooms.push({
          roomId: room.roomId,
          gameName: room.gameMap.name,
          gameImage: room.gameMap.image,
          gameDescription: room.gameMap.description,
          gameMode: room.gameMap.mode,
          gameDimension: room.gameMap.dimension,
          playerCount: room.listPlayers.length,
          maxPlayers: room.gameMap.nbPlayers || 4,
          gameAvailability: room.gameAvailability,
          adminId: room.adminId,
          entryFee: room.entryFee,
          dropInEnabled: false,
        });
      }
    });

    return waitingRooms;
  }

  /**
   * Emit waiting rooms update to all connected clients
   */
  emitWaitingRoomsUpdate() {
    if (this.io) {
      const waitingRooms = this.getWaitingRooms();
      // Diagnostic log: how many rooms and sample ids
      const sampleIds = waitingRooms.slice(0, 5).map((r) => r.roomId).join(', ');
      // Use server logger for visibility through NestJS
      // eslint-disable-next-line no-console
      console.log(`UPDATE waiting-rooms: emitting ${waitingRooms.length} room(s). Sample ids: [${sampleIds}]`);
      this.io.emit(ServerToClientEvent.WaitingRoomsUpdated, waitingRooms);
    }
  }
}
