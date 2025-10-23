import { CommonModule, NgClass } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { MatSnackBar } from '@angular/material/snack-bar';
import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
import { WaitingRoomsService, WaitingRoom } from '@app/services/waiting-rooms/waiting-rooms.service';
import { GameService } from '@app/services/sockets/game/game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { JoinGameService } from '@app/services/sockets/join-game/join-game.service';
import { ServerToClientEvent, ClientToServerEvent } from '@common/socket.events';
import { GameAvailability, Room } from '@common/interfaces/room';
import { Avatar, Player } from '@common/interfaces/player';
import { TranslateModule } from '@ngx-translate/core';
import { DoorClosed, DoorOpen, Globe, LucideAngularModule, Users, CircleDollarSign } from 'lucide-angular';

@Component({
  selector: 'app-waiting-rooms-list',
  standalone: true,
  imports: [CommonModule, NgClass, CharacterCreatorComponent, TranslateModule, LucideAngularModule],
  templateUrl: './waiting-rooms-list.component.html',
  styleUrl: './waiting-rooms-list.component.scss',
})
export class WaitingRoomsListComponent implements OnInit {
  waitingRooms: WaitingRoom[] = [];
  selectedRoom: WaitingRoom | null = null;
  isLoading = false;
  isCharacterFormVisible = false;
  availableAvatars: Avatar[] = [];
  currentRoomId: string = '';

  public GameAvailability = GameAvailability;
  readonly DoorOpen = DoorOpen;
  readonly DoorClosed = DoorClosed;
  readonly Globe = Globe;
  readonly Users = Users;
  readonly CircleDollarSign = CircleDollarSign

  constructor(
    private waitingRoomsService: WaitingRoomsService,
    private gameService: GameService,
    private socketCommunicationService: SocketCommunicationService,
    private joinGameService: JoinGameService,
    private snackBar: MatSnackBar,
  ) {}

  ngOnInit() {
    this.loadWaitingRooms();
    this.setupWebSocketListeners();
  }

  mockRooms: WaitingRoom[] = [{
    roomId: '1234',
    gameName: 'hola',
    gameImage: './assets/images/maps/example_map.jpg',
    gameDescription: 'game description',
    gameMode: 'CTF',
    gameDimension: 10,
    playerCount: 2,
    maxPlayers: 4,
    gameAvailability: GameAvailability.FriendsOnly as string,
    adminId: '6969',
    entryFee: 0,
    dropInEnabled: false,
  },
{
    roomId: '5678',
    gameName: 'bye',
    gameImage: './assets/images/maps/example_map.jpg',
    gameDescription: 'other game description',
    gameMode: 'Classic',
    gameDimension: 15,
    playerCount: 4,
    maxPlayers: 4,
    gameAvailability: GameAvailability.Public as string,
    adminId: '132123',
    entryFee: 15,
    dropInEnabled: true,
  }]

  private setupWebSocketListeners() {
    this.socketCommunicationService.on(ServerToClientEvent.WaitingRoomsUpdated, (rooms: WaitingRoom[]) => {
      // Diagnostic log for updates from server
      // eslint-disable-next-line no-console
      console.log('CLIENT UPDATE waiting-rooms:', {
        count: rooms?.length ?? 0,
        sampleIds: (rooms ?? []).slice(0, 5).map((r) => r.roomId),
      });
      this.waitingRooms = rooms;
    });

    this.socketCommunicationService.on(ServerToClientEvent.CharacterSelected, (availableAvatars: Avatar[]) => {
      this.availableAvatars = availableAvatars;
    });
  }

  loadWaitingRooms() {
    this.isLoading = true;
    // Diagnostic log for HTTP ask
    // eslint-disable-next-line no-console
    console.log('CLIENT ASK waiting-rooms: fetching list via HTTP');
    this.waitingRoomsService.getWaitingRooms().subscribe({
      next: (rooms) => {
        // eslint-disable-next-line no-console
        console.log('CLIENT ASK waiting-rooms: response received', {
          count: rooms?.length ?? 0,
          sampleIds: (rooms ?? []).slice(0, 5).map((r) => r.roomId),
        });
        this.waitingRooms = rooms;
        this.isLoading = false;
      },
      error: (error) => {
        // eslint-disable-next-line no-console
        console.error('CLIENT ASK waiting-rooms: error loading waiting rooms', error);
        this.snackBar.open('Erreur lors du chargement des parties', 'Fermer', {
          duration: 3000,
        });
        this.isLoading = false;
      }
    });
  }

  selectRoom(room: WaitingRoom) {
    this.selectedRoom = room;
  }

  joinRoom(room: WaitingRoom) {
    if (!room) return;

    this.socketCommunicationService.connect();
    this.currentRoomId = room.roomId;
    this.gameService.joinRoom(room.roomId);

    this.socketCommunicationService.on(ServerToClientEvent.JoinedRoom, (roomInfo: Room) => {
      this.isCharacterFormVisible = true;
      this.availableAvatars = roomInfo.availableAvatars;
    });

    this.socketCommunicationService.on(ServerToClientEvent.JoinError, (error) => {
      let errorMessage = 'Erreur lors de la connexion à la partie';
      switch (error) {
        case 'roomNotFound':
          errorMessage = 'Cette partie n\'existe plus';
          break;
        case 'friendsOnlyAccess':
          errorMessage = 'Cette partie est réservée aux amis';
          break;
        case 'serverError':
          errorMessage = 'Erreur du serveur';
          break;
      }
      this.snackBar.open(errorMessage, 'Fermer', { duration: 3000 });
    });
  }

  getAvailabilityText(availability: string): string {
    switch (availability) {
      case GameAvailability.Public:
        return 'Public';
      case GameAvailability.FriendsOnly:
        return 'Amis seulement';
      case 'private':
        return 'Privé';
      default:
        return 'Inconnu';
    }
  }

  getAvailabilityClass(availability: string): string {
    switch (availability) {
      case GameAvailability.Public:
        return 'availability-public';
      case GameAvailability.FriendsOnly:
        return 'availability-friends';
      case 'private':
        return 'availability-private';
      default:
        return 'availability-unknown';
    }
  }

  joinLobby(event: {player: Player, availability: GameAvailability}) {
    this.joinGameService.joinLobby(event.player);
  }

  selectedAvatar(avatar: Avatar) {
    this.socketCommunicationService.send(ClientToServerEvent.SelectCharacter, avatar);
  }

  leaveGame() {
    this.isCharacterFormVisible = false;
    this.socketCommunicationService.send(ClientToServerEvent.LeaveRoom, this.currentRoomId);
    this.currentRoomId = '';
  }

}