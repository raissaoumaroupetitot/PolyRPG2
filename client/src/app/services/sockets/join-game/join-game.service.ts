import { Injectable } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { Router } from '@angular/router';
import { SimpleDialogComponent } from '@app/components/simple-dialog/simple-dialog.component';
import { GameService } from '@app/services/sockets/game/game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
//import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';
import { Player } from '@common/interfaces/player';
import { Room, GameAvailability } from '@common/interfaces/room';
import { PathRoute } from '@common/interfaces/route';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';

@Injectable({
    providedIn: 'root',
})
export class JoinGameService {
    readonly errorMessagesConnection = new Map<string, string>([
        ['invalidFormat', 'Le code doit être composé de 4 chiffres'],
        ['roomNotFound', 'La partie est inexistante'],
        ['roomLocked', 'La partie est verrouillée'],
        ['friendsOnlyAccess', 'Cette partie est réservée aux amis de l\'hôte'],
        ['insufficientFunds', 'Fonds insuffisants pour entrer dans cette partie'],
    ]);

    constructor(
        private socketCommunicationService: SocketCommunicationService,
        private dialog: MatDialog,
        private router: Router,
        private gameService: GameService,
        //private userAccountService: UserAccountService,
    ) {}

    async connect() {
        await this.socketCommunicationService.connect();
    }

    getErrorMessage(errorType?: string) {
        if (!errorType) {
            return;
        }
        return this.errorMessagesConnection.get(errorType);
    }

    onJoinGame(roomInfo: Room) {
        this.gameService.setRoomId(roomInfo.roomId);
        this.gameService.selectedGame = roomInfo.gameMap;
        this.gameService.gameAvailability = roomInfo.gameAvailability || GameAvailability.Public;
        this.gameService.entryFee = roomInfo.entryFee || 0;

        //this.userAccountService.updateBalance(-this.gameService.entryFee);
    }

    joinLobby(player: Player) {
        this.socketCommunicationService.send(ClientToServerEvent.IsLocked, this.gameService.roomId);
        this.socketCommunicationService.once(ServerToClientEvent.IsRoomLocked, (isLocked: boolean) => {
            this.onIsRoomLocked(player, isLocked);
        });
    }

    handleJoinGame(accessCode: string, callback: (roomInfo: Room | null, message: string) => void) {
        this.socketCommunicationService.send(ClientToServerEvent.JoinRoom, accessCode);
        this.socketCommunicationService.on<Room>(ServerToClientEvent.JoinedRoom, (roomInfo: Room) => {
            this.onJoinGame(roomInfo);
            callback(roomInfo, '');
        });
        this.socketCommunicationService.on(ServerToClientEvent.JoinError, (res: string) => {
            const errorMessage = this.getErrorMessage(res) ?? '';
            callback(null, errorMessage);
        });
    }

    onIsRoomLocked(player: Player, isLocked: boolean) {
        if (isLocked) {
            this.handleLockedRoom();
        } else {
            this.socketCommunicationService.send(ClientToServerEvent.CreatePlayer, player);
            this.router.navigate([PathRoute.Lobby], { queryParams: { roomCode: this.gameService.roomId } });
        }
    }

    handleLockedRoom() {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: 'Partie verrouillée',
                messages: ['Veuillez réessayer plus tard ou retourner au menu principal '],
                options: ['Quitter', 'Rester'],
                confirm: true,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === 'left') {
                this.socketCommunicationService.send(ClientToServerEvent.LeaveRoom, {roomId: this.gameService.roomId, giveBackEntryFee: false});
                this.router.navigate([PathRoute.Home]);
            }
        });
    }
}
