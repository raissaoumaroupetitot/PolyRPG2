import { Timer } from "@app/classes/timer/timer";
import { ACCESS_CODE_LENGTH, MAX_ACCESS_CODE_VALUE } from "@app/constants";
import { GameTimers } from "@app/interfaces/game-timers";
import { defaultGlobalStats } from "@app/mocks/default-global-stats";
import { ChatService } from "@app/services/chat/chat.service";
import { avatars } from "@common/avatars-info";
import { Game } from "@common/interfaces/game";
import { GameStatus, Room, GameAvailability } from "@common/interfaces/room";
import { ServerToClientEvent } from "@common/socket.events";
import { Injectable } from "@nestjs/common";
import { Server, Socket } from "socket.io";

@Injectable()
export class RoomService {
  rooms = new Map<string, Room>();
  private gameTimers = new Map<string, GameTimers>();

  private adminList: string[] = [];
  private io: Server;

  constructor(private chatService: ChatService) {}

  setServer(io: Server) {
    this.io = io;
  }

  getServer(): Server {
    if (!this.io) {
      throw new Error("Server is not initialized");
    }
    return this.io;
  }

  createRoom(socket: Socket, game: Game, gameAvailability: GameAvailability): Room {
    const roomCode: string = this.getNewRoomCode();
    const room: Room = {
      gameMap: game,
      roomId: roomCode,
      listPlayers: [],
      availableAvatars: avatars.map((avatar) => ({
        ...avatar,
        isTaken: false,
      })),
      adminId: socket.id,
      isLocked: false,
      gameStatus: GameStatus.Lobby,
      globalPostGameStats: defaultGlobalStats,
      gameAvailability: gameAvailability
    };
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
        "La partie a été annulée. Vous serez redirigés vers le menu principal."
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
          maxPlayers: room.gameMap.nbPlayers || 4, // Default max players if not specified
          gameAvailability: room.gameAvailability,
          adminId: room.adminId,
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
