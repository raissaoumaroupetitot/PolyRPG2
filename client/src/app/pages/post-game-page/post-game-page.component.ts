import { CommonModule } from "@angular/common";
import { Component, OnDestroy, OnInit, ViewChild } from "@angular/core";
import { ChatBoxComponent } from "@app/components/chat-box/chat-box.component";
import { PlayerStatisticsComponent } from "@app/components/player-statistics/player-statistics.component";
import { PostGameAttributeComponent } from "@app/components/post-game-attribute/post-game-attribute.component";
import { SingleGlobalStatComponent } from "@app/components/single-global-stat/single-global-stat.component";
import { GLOBAL_STAT_TYPES, LOSER_PRIZE, WINNER_PRIZE } from "@app/constants";
import { defaultGlobalStats } from "@app/mocks/default-global-stats";
import { PostGameService } from "@app/services/post-game/post-game.service";
import { GameService } from "@app/services/sockets/game/game.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { GlobalPostGameStat } from "@common/interfaces/global-post-game-stats";
import { HeaderComponent } from "@app/components/header/header.component";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { TranslateModule, TranslateService } from "@ngx-translate/core";
import { Player } from "@common/interfaces/player";
import { ChallengeKey } from "@common/interfaces/challenges";
import { ChallengeService } from "@app/services/user-account/challenge/challenge.service";

@Component({
    selector: "app-post-game-page",
    standalone: true,
    imports: [
        PlayerStatisticsComponent,
        ChatBoxComponent,
        CommonModule,
        PostGameAttributeComponent,
        SingleGlobalStatComponent,
        HeaderComponent,
        TranslateModule
    ],
    templateUrl: "./post-game-page.component.html",
    styleUrl: "./post-game-page.component.scss",
})
export class PostGamePageComponent implements OnInit, OnDestroy {
    @ViewChild(HeaderComponent) headerComponent!: HeaderComponent;
    
    globalStats: GlobalPostGameStat[] = GLOBAL_STAT_TYPES;
    balanceVariation: number = 0;

    constructor(
        private socketCommunicationService: SocketCommunicationService,
        public postGameService: PostGameService,
        private gameService: GameService,
        private userAccountService: UserAccountService,
        private translateService: TranslateService,
        private challengeService: ChallengeService
    ) {}

    titre() {
        return (
            this.translateService.instant('POST_GAME_LOBBY.TITLE') + ': ' +
            (this.postGameService.isFlagMode ? 
                this.translateService.instant('POST_GAME_LOBBY.CTF') : 
                this.translateService.instant('POST_GAME_LOBBY.CLASSIC'))
        );
    }

    get balanceUpdate(): number {
        return this.balanceVariation;
    }

    get isFriendsBarOpen(): boolean {
        return this.headerComponent?.friendsBarOpen ?? false;
    }

    ngOnInit() {
        this.postGameService.computeStats();
        this.computeBalanceVariation();
    }

    rewardChallenge(): number {
        const player = this.getCurrentPlayer();
        const challenge = player.assignedChallenge;
        
        if (!challenge?.id || !challenge?.reward) {
            return 0;
        }

        const { key, reward, goal } = challenge;
        const stats = player.postGameStats;
        
        let achieved = false;
        
        switch (key) {
            case ChallengeKey.VisitedTiles:
                achieved = stats.tilesVisited >= goal;
                break;
            case ChallengeKey.Evasions:
                achieved = stats.evasions >= goal;
                break;
            case ChallengeKey.Items:
                achieved = stats.itemsObtained >= goal;
                break;
            case ChallengeKey.Wins:
                achieved = stats.victories >= goal;
                break;
            case ChallengeKey.DoorsInteracted:
                achieved = stats.doorsInteracted >= goal;
                break;
        }

        if (achieved) {
            this.challengeService.incrementChallengesCompleted().catch(error => {
                console.error('Failed to increment challenge statistics:', error);
            });
        }
        
        return achieved ? reward : 0;
    }

    computeBalanceVariation() {
        const entryFee = this.postGameService.gameRoom.entryFee ?? 0;
        const nbPlayers = this.postGameService.players.length;
        const totalPrizePool = entryFee * nbPlayers;
        const isWinner = this.postGameService.isCurrentPlayerWinner();
        const challengeReward = this.rewardChallenge();
        
        const basePrize = isWinner ? WINNER_PRIZE : LOSER_PRIZE;
        
        let poolShare = 0;
        if (totalPrizePool > 0) {
            poolShare = isWinner 
                ? Math.floor((totalPrizePool * 2) / 3)
                : Math.floor(totalPrizePool / 3 / (nbPlayers - 1));
        }
        
        this.balanceVariation = basePrize + poolShare + challengeReward;
        this.userAccountService.adjustBalance(this.balanceVariation, true);
    }

    quitPostGameLobby() {
        this.gameService.openQuitPostGameLobby(
            this.postGameService.gameRoom.roomId
        );
    }

    getPostGameStatTypes() {
        return this.postGameService.postGameStatTypes;
    }

    getCurrentPlayer(): Player {
        return this.getPlayers().find(player => player.id === this.getSocketId()) ?? this.getPlayers()[0];
    }

    getSocketId() {
        return this.socketCommunicationService.socket?.id;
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