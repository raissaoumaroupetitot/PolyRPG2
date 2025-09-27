import { Component } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
import { HeaderComponent } from '@app/components/header/header.component';
import { JoinGameService } from '@app/services/sockets/join-game/join-game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { Avatar, Player } from '@common/interfaces/player';
import { Room,  GameAvailability } from '@common/interfaces/room';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';

@Component({
    selector: 'app-join-game',
    standalone: true,
    imports: [FormsModule, CharacterCreatorComponent, RouterLink, HeaderComponent],
    templateUrl: './join-game.component.html',
    styleUrl: './join-game.component.scss',
})
export class JoinGameComponent {
    accessCode: string;
    isCharacterFormVisible: boolean = false;
    errorMessage: string = '';
    submitForm: boolean = false;
    availableAvatars: Avatar[] = [];

    constructor(
        private socketCommunicationService: SocketCommunicationService,
        private joinGameService: JoinGameService,
    ) {
        this.joinGameService.connect();
        this.socketCommunicationService.on(ServerToClientEvent.CharacterSelected, (availableAvatars: Avatar[]) => {
            this.availableAvatars = availableAvatars;
        });
    }

    joinGame(accessCode: string) {
        this.submitForm = true;
        this.errorMessage = '';
        this.joinGameService.handleJoinGame(accessCode, (roomInfo: Room | null, message: string) => {
            if (roomInfo) {
                this.isCharacterFormVisible = true;
                this.availableAvatars = roomInfo.availableAvatars;
            } else {
                this.errorMessage = message;
            }
        });
    }

    joinLobby(event: {player: Player, availability: GameAvailability}) {
        this.joinGameService.joinLobby(event.player);
    }

    selectedAvatar(avatar: Avatar) {
        this.socketCommunicationService.send(ClientToServerEvent.SelectCharacter, avatar);
    }

    leaveGame(roomCode: string) {
        this.isCharacterFormVisible = false;
        this.socketCommunicationService.send(ClientToServerEvent.LeaveRoom, roomCode);
        this.accessCode = '';
    }
}
