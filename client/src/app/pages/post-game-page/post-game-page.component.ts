import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit } from '@angular/core';
import { ChatBoxComponent } from '@app/components/chat-box/chat-box.component';
import { PlayerStatisticsComponent } from '@app/components/player-statistics/player-statistics.component';
import { PostGameAttributeComponent } from '@app/components/post-game-attribute/post-game-attribute.component';
import { SingleGlobalStatComponent } from '@app/components/single-global-stat/single-global-stat.component';
import { GLOBAL_STAT_TYPES, LOSER_PRIZE, WINNER_PRIZE } from '@app/constants';
import { defaultGlobalStats } from '@app/mocks/default-global-stats';
import { PostGameService } from '@app/services/post-game/post-game.service';
import { GameService } from '@app/services/sockets/game/game.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { GlobalPostGameStat } from '@common/interfaces/global-post-game-stats';
import { HeaderComponent } from "@app/components/header/header.component";
import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';

@Component({
    selector: 'app-post-game-page',
    standalone: true,
    imports: [PlayerStatisticsComponent, ChatBoxComponent, CommonModule, PostGameAttributeComponent, SingleGlobalStatComponent, HeaderComponent],
    templateUrl: './post-game-page.component.html',
    styleUrl: './post-game-page.component.scss',
})
export class PostGamePageComponent implements OnInit, OnDestroy {
    globalStats: GlobalPostGameStat[] = GLOBAL_STAT_TYPES;
    balanceVariation: number = 0;

    constructor(
        private socketCommunicationService: SocketCommunicationService,
        public postGameService: PostGameService,
        private gameService: GameService,
        private userAccountService: UserAccountService,
    ) {}

    titre() {
        return "Statistiques de fin de partie " + (this.postGameService.isFlagMode ? "CTF" : "Partie Classique");
    }

    get balanceUpdate(): number {
       return this.balanceVariation;
    }

    ngOnInit() {
        this.postGameService.computeStats();
        this.computeBalanceVariation();
    }

    computeBalanceVariation() {
        const entryFee = this.postGameService.gameRoom.entryFee ?? 0;
        const nbPlayers = this.postGameService.players.length;

        const totalPrizePool = entryFee * nbPlayers;
        const isWinner = this.postGameService.isCurrentPlayerWinner();
        //const currentBalance = this.userAccountService.accountDetails()?.balance ?? 0;
        
        if(totalPrizePool === 0){
            this.balanceVariation = isWinner ? WINNER_PRIZE : LOSER_PRIZE;
        }
        else{
            // Assuming there is 1 winner
            // this.balanceVariation = isWinner ? Math.floor(totalPrizePool * 2/3) : Math.floor((totalPrizePool * 1/3)/(nbPlayers-1));
           
            // TODO: CLARIFY ???
            this.balanceVariation = isWinner ? Math.floor(totalPrizePool * 2/3) + WINNER_PRIZE: Math.floor((totalPrizePool * 1/3)/(nbPlayers-1)) + LOSER_PRIZE;
        }

        // const newBalance = currentBalance + this.balanceVariation;
        // this.userAccountService.updateBalance(newBalance);

        this.userAccountService.adjustBalance(this.balanceVariation);
    }

    quitPostGameLobby() {
        this.gameService.openQuitPostGameLobby(this.postGameService.gameRoom.roomId);
    }

    getPostGameStatTypes() {
        return this.postGameService.postGameStatTypes;
    }

    getPlayers() {
        return this.postGameService.players;
    }

    isFlagMode() {
        return this.postGameService.isFlagMode;
    }

    getSelectedAttribute() {
        return this.postGameService.selectedAttribute;
    }

    getExplanations() {
        return this.postGameService.explanations;
    }

    ngOnDestroy() {
        this.postGameService.globalStats = defaultGlobalStats;
        this.socketCommunicationService.disconnect();
    }
}
