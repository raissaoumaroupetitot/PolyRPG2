// import { CommonModule } from '@angular/common';
// import { Component, OnDestroy } from '@angular/core';
// import { MatSnackBar } from '@angular/material/snack-bar';
// import { Router, RouterLink } from '@angular/router';
// import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
// import { GameListComponent } from '@app/components/game-list/game-list.component';
// import { HeaderComponent } from '@app/components/header/header.component';
// import { MESSAGE_DURATION_CHARACTER_FORM } from '@app/constants';
// import { GameListService } from '@app/services/game-list/game-list.service';
// import { GameService } from '@app/services/sockets/game/game.service';
// import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
// import { avatars } from '@common/avatars-info';
// import { Game } from '@common/interfaces/game';
// import { Player } from '@common/interfaces/player';
// import { Room } from '@common/interfaces/room';
// import { PathRoute } from '@common/interfaces/route';
// import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';
// import { Subscription } from 'rxjs';

// @Component({
//     selector: 'app-create-game-page',
//     standalone: true,
//     imports: [GameListComponent, RouterLink, CharacterCreatorComponent, CommonModule,HeaderComponent],
//     templateUrl: './create-game-page.component.html',
//     styleUrl: '../../../common/css/game-list-page.scss',
// })
// export class CreateGamePageComponent implements OnDestroy {
//     isCharacterFormVisible: boolean = false;
//     selectedGame: Game | null = null;
//     roomCode: string;
//     gameName: string;
//     availableAvatars = avatars;

//     private subscription: Subscription = new Subscription();

//     constructor(
//         private gameListService: GameListService,
//         private snackBar: MatSnackBar,
//         private socketCommunicationService: SocketCommunicationService,
//         private gameService: GameService,
//         private router: Router,
//     ) {
//         this.subscription.add(
//             this.gameListService.selectedGameSubject.subscribe((game: Game | null) => {
//                 this.selectedGame = game;
//             }),
//         );
//     }

//     showCharacterForm() {
//         if (!this.selectedGame) {
//             this.snackBar.open('Veuillez sélectionner un jeu avant de créer la partie', 'Fermer', {
//                 duration: MESSAGE_DURATION_CHARACTER_FORM,
//             });
//             return;
//         }
//         this.gameListService.checkIfVisibleGameExists(this.selectedGame).subscribe((game: Game | null) => {
//             if (game) {
//                 this.isCharacterFormVisible = true;
//                 this.gameListService.chosenGameSubject.next(game);
//                 this.socketCommunicationService.connect();
//             } else {
//                 this.snackBar.open("Le jeu sélectionné n'existe pas ou a été caché", 'Fermer', {
//                     duration: MESSAGE_DURATION_CHARACTER_FORM,
//                 });
//             }
//         });
//     }

//     joinLobby(player: Player) {
//         this.createRoom();
//         this.socketCommunicationService.send(ClientToServerEvent.CreatePlayer, player);
//     }

//     hideCharacterForm() {
//         this.isCharacterFormVisible = false;
//         this.socketCommunicationService.disconnect();
//     }

//     createRoom() {
//         this.socketCommunicationService.send(ClientToServerEvent.CreateRoom, this.selectedGame);
//         this.socketCommunicationService.on(ServerToClientEvent.RoomCreated, (roomInfo: Room) => {
//             this.gameService.selectedGame = roomInfo.gameMap;
//             this.roomCode = roomInfo.roomId;
//             this.gameService.setRoomId(this.roomCode);
//             this.gameService.joinRoom(this.roomCode);
//             this.router.navigate([PathRoute.Lobby], { queryParams: { roomCode: this.roomCode } });
//         });
//     }

//     ngOnDestroy() {
//         this.gameListService.selectedGameSubject.next(null);
//         this.subscription.unsubscribe();
//     }
// }






import { CommonModule } from '@angular/common';
import { Component, OnDestroy } from '@angular/core';
import { MatSnackBar } from '@angular/material/snack-bar';
import { Router, RouterLink } from '@angular/router';
import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
import { GameListComponent } from '@app/components/game-list/game-list.component';
import { HeaderComponent } from '@app/components/header/header.component';
import { MESSAGE_DURATION_CHARACTER_FORM } from '@app/constants';
import { GameListService } from '@app/services/game-list/game-list.service';
import { GameService } from '@app/services/sockets/game/game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { avatars } from '@common/avatars-info';
import { Game } from '@common/interfaces/game';
import { Player } from '@common/interfaces/player';
import { Room, GameAvailability } from '@common/interfaces/room';
import { PathRoute } from '@common/interfaces/route';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';
import { Subscription } from 'rxjs';

@Component({
    selector: 'app-create-game-page',
    standalone: true,
    imports: [GameListComponent, RouterLink, CharacterCreatorComponent, CommonModule, HeaderComponent],
    templateUrl: './create-game-page.component.html',
    styleUrl: '../../../common/css/game-list-page.scss',
})
export class CreateGamePageComponent implements OnDestroy {
    isCharacterFormVisible: boolean = false;
    selectedGame: Game | null = null;
    roomCode: string;
    gameName: string;
    availableAvatars = avatars;
    selectedAvailability: GameAvailability = GameAvailability.Public;

    private subscription: Subscription = new Subscription();

    constructor(
        private gameListService: GameListService,
        private snackBar: MatSnackBar,
        private socketCommunicationService: SocketCommunicationService,
        private gameService: GameService,
        private router: Router,
    ) {
        this.subscription.add(
            this.gameListService.selectedGameSubject.subscribe((game: Game | null) => {
                this.selectedGame = game;
            }),
        );
    }

    showCharacterForm() {
        if (!this.selectedGame) {
            this.snackBar.open('Veuillez sélectionner un jeu avant de créer la partie', 'Fermer', {
                duration: MESSAGE_DURATION_CHARACTER_FORM,
            });
            return;
        }
        this.gameListService.checkIfVisibleGameExists(this.selectedGame).subscribe((game: Game | null) => {
            if (game) {
                this.isCharacterFormVisible = true;
                this.gameListService.chosenGameSubject.next(game);
                this.socketCommunicationService.connect();
            } else {
                this.snackBar.open("Le jeu sélectionné n'existe pas ou a été caché", 'Fermer', {
                    duration: MESSAGE_DURATION_CHARACTER_FORM,
                });
            }
        });
    }

    joinLobby(event: {player: Player, availability: GameAvailability}) {
        // Store the selected availability for room creation
        this.selectedAvailability = event.availability;
        this.createRoom();
        this.socketCommunicationService.send(ClientToServerEvent.CreatePlayer, event.player);
    }

    hideCharacterForm() {
        this.isCharacterFormVisible = false;
        this.socketCommunicationService.disconnect();
    }

    createRoom() {
        // Create room data with availability information
        const roomData = {
            game: this.selectedGame,
            gameAvailability: this.selectedAvailability
        };
        
        this.socketCommunicationService.send(ClientToServerEvent.CreateRoom, roomData);
        this.socketCommunicationService.on(ServerToClientEvent.RoomCreated, (roomInfo: Room) => {
            this.gameService.selectedGame = roomInfo.gameMap;
            this.roomCode = roomInfo.roomId;
            this.gameService.setRoomId(this.roomCode);
            this.gameService.joinRoom(this.roomCode);
            this.router.navigate([PathRoute.Lobby], { queryParams: { roomCode: this.roomCode } });
        });
    }

    ngOnDestroy() {
        this.gameListService.selectedGameSubject.next(null);
        this.subscription.unsubscribe();
    }
}