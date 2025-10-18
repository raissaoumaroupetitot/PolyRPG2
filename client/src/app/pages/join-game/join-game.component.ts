import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { RouterLink } from '@angular/router';
import { CharacterCreatorComponent } from '@app/components/character-creator/character-creator.component';
import { HeaderComponent } from '@app/components/header/header.component';
import { JoinGameService } from '@app/services/sockets/join-game/join-game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { AvatarsPurchaseService } from '@app/services/user-account/avatars-purchase/avatars-purchase.service';
import { Avatar, Player } from '@common/interfaces/player';
import { Room, GameAvailability } from '@common/interfaces/room';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';
import { TranslateModule } from '@ngx-translate/core';

@Component({
    selector: 'app-join-game',
    standalone: true,
    imports: [FormsModule, CharacterCreatorComponent, RouterLink, HeaderComponent, TranslateModule],
    templateUrl: './join-game.component.html',
    styleUrl: './join-game.component.scss',
})
export class JoinGameComponent implements OnInit {
    accessCode: string;
    isCharacterFormVisible: boolean = false;
    errorMessage: string = '';
    submitForm: boolean = false;
    availableAvatars: Avatar[] = [];
    userOwnedAvatars: Avatar[] = [];
    roomEntryFee: number = 0;

    constructor(
        private socketCommunicationService: SocketCommunicationService,
        private joinGameService: JoinGameService,
        private avatarsPurchaseService: AvatarsPurchaseService,
    ) {
        this.joinGameService.connect();
        this.socketCommunicationService.on(ServerToClientEvent.CharacterSelected, (serverAvatars: Avatar[]) => {
            this.availableAvatars = this.mergeAvatars(serverAvatars, this.userOwnedAvatars);
        });
    }

    async ngOnInit(): Promise<void> {
        this.userOwnedAvatars = await this.avatarsPurchaseService.loadAvatars();
        this.availableAvatars = this.userOwnedAvatars;
    }

    joinGame(accessCode: string) {
        this.submitForm = true;
        this.errorMessage = '';
        this.joinGameService.handleJoinGame(accessCode, (roomInfo: Room | null, message: string) => {
            if (roomInfo) {
                this.isCharacterFormVisible = true;
                this.roomEntryFee = roomInfo.entryFee ?? 0;
                this.availableAvatars = this.mergeAvatars(roomInfo.availableAvatars, this.userOwnedAvatars);
            } else {
                this.errorMessage = message;
            }
        });
    }

    private mergeAvatars(serverAvatars: Avatar[], userOwnedAvatars: Avatar[]): Avatar[] {
        const serverAvatarMap = new Map<string, Avatar>();
        serverAvatars.forEach(avatar => {
            serverAvatarMap.set(avatar.src, avatar);
        });

        const mergedAvatars = userOwnedAvatars.map(userAvatar => {
            const serverAvatar = serverAvatarMap.get(userAvatar.src);
            if (serverAvatar) {
                return { ...userAvatar, isSelected: serverAvatar.isSelected, isTaken: serverAvatar.isTaken };
            }
            return userAvatar;
        });

        return mergedAvatars;
    }

    joinLobby(event: { player: Player; availability: GameAvailability }) {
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