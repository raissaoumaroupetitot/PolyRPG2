import { CommonModule } from '@angular/common';
import { Component, OnInit, OnDestroy } from '@angular/core';
import { MatSnackBar } from '@angular/material/snack-bar';
import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
import { WaitingRoom }from '@common/interfaces/waiting-room'
import { GameService } from '@app/services/sockets/game/game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { JoinGameService } from '@app/services/sockets/join-game/join-game.service';
import { ServerToClientEvent, ClientToServerEvent } from '@common/socket.events';
import { GameAvailability, Room } from '@common/interfaces/room';
import { Avatar, Player } from '@common/interfaces/player';
import { TranslateModule } from '@ngx-translate/core';
import { DoorClosed, DoorOpen, Globe, LucideAngularModule, Users, CircleDollarSign } from 'lucide-angular';
import { AvatarsPurchaseService } from '@app/services/user-account/avatars-purchase/avatars-purchase.service';
import { Game } from '@common/interfaces/game';

@Component({
  selector: "app-waiting-rooms-list",
  standalone: true,
  imports: [
    CommonModule,
    CharacterCreatorComponent,
    TranslateModule,
    LucideAngularModule,
  ],
  templateUrl: "./waiting-rooms-list.component.html",
  styleUrl: "./waiting-rooms-list.component.scss",
})
export class WaitingRoomsListComponent implements OnInit, OnDestroy {
  waitingRooms: WaitingRoom[] = [];
  isLoading = false;
  isCharacterFormVisible = false;
  availableAvatars: Avatar[] = [];
  userOwnedAvatars: Avatar[] = [];
  currentRoomId: string = '';
  selectedGame: Game | null = null;

  public GameAvailability = GameAvailability;
  readonly DoorOpen = DoorOpen;
  readonly DoorClosed = DoorClosed;
  readonly Globe = Globe;
  readonly Users = Users;
  readonly CircleDollarSign = CircleDollarSign;

  constructor(
    private gameService: GameService,
    private socketCommunicationService: SocketCommunicationService,
    private joinGameService: JoinGameService,
    private snackBar: MatSnackBar,
    private avatarsPurchaseService: AvatarsPurchaseService
  ) {}

  async ngOnInit(): Promise<void> {
    this.userOwnedAvatars = await this.avatarsPurchaseService.loadAvatars();
    this.setupWebSocketListeners();
    this.socketCommunicationService.connect();
    this.loadWaitingRooms();
  }

  private setupWebSocketListeners() {
    this.socketCommunicationService.on(
      ServerToClientEvent.WaitingRoomsUpdated,
      (rooms: WaitingRoom[]) => {
        // Diagnostic log for updates from server
        // eslint-disable-next-line no-console
        console.log("CLIENT UPDATE waiting-rooms:", {
          count: rooms?.length ?? 0,
          sampleIds: (rooms ?? []).slice(0, 5).map((r) => r.roomId),
        });
        this.waitingRooms = rooms;
        this.isLoading = false;
      }
    );

    this.socketCommunicationService.on(
      ServerToClientEvent.CharacterSelected,
      (serverAvatars: Avatar[]) => {
        this.availableAvatars = this.joinGameService.mergeAvatars(
          serverAvatars,
          this.userOwnedAvatars
        );
      }
    );
  }

  loadWaitingRooms() {
    this.isLoading = true;
    this.socketCommunicationService.send(
      ClientToServerEvent.GetWaitingRooms,
      null
    );

    setTimeout(() => {
      if (this.isLoading) {
        this.isLoading = false;
      }
    }, 3000);
  }

  joinRoom(room: WaitingRoom) {
    if (!room) return;

    this.socketCommunicationService.connect();
    this.currentRoomId = room.roomId;
    this.gameService.joinRoom(room.roomId);

    this.socketCommunicationService.on(ServerToClientEvent.JoinedRoom, (roomInfo: Room) => {
      this.isCharacterFormVisible = true;
      this.availableAvatars = this.joinGameService.mergeAvatars(roomInfo.availableAvatars, this.userOwnedAvatars);
      this.selectedGame = roomInfo.gameMap;
    });

    this.socketCommunicationService.on(
      ServerToClientEvent.JoinError,
      (error) => {
        if (error === "insufficientFunds") {
          return;
        }

        let errorMessage = "Erreur lors de la connexion à la partie";
        switch (error) {
          case "roomNotFound":
            errorMessage = "Cette partie n'existe plus";
            break;
          case "friendsOnlyAccess":
            errorMessage = "Cette partie est réservée aux amis";
            break;
          case "serverError":
            errorMessage = "Erreur du serveur";
            break;
          case "roomFull":
            errorMessage = "Cette partie est pleine";
            break;
        }
        this.snackBar.open(errorMessage, "Fermer", { duration: 3000 });
      }
    );
  }

  getAvailabilityText(availability: string): string {
    switch (availability) {
      case GameAvailability.Public:
        return "Public";
      case GameAvailability.FriendsOnly:
        return "Amis seulement";
      case "private":
        return "Privé";
      default:
        return "Inconnu";
    }
  }

  getAvailabilityClass(availability: string): string {
    switch (availability) {
      case GameAvailability.Public:
        return "availability-public";
      case GameAvailability.FriendsOnly:
        return "availability-friends";
      case "private":
        return "availability-private";
      default:
        return "availability-unknown";
    }
  }

  joinGame(event: {player: Player, availability: GameAvailability}) {
    this.joinGameService.joinLobby(event.player);
  }

  selectedAvatar(avatar: Avatar) {
    this.socketCommunicationService.send(
      ClientToServerEvent.SelectCharacter,
      avatar
    );
  }

  leaveGame() {
    this.isCharacterFormVisible = false;
    this.socketCommunicationService.send(
      ClientToServerEvent.LeaveRoom,
      this.currentRoomId
    );
    this.currentRoomId = "";
  }

  ngOnDestroy() {
    this.socketCommunicationService.off(
      ServerToClientEvent.WaitingRoomsUpdated
    );
    this.socketCommunicationService.off(ServerToClientEvent.CharacterSelected);
  }
}
