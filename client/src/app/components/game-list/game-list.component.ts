import { CommonModule, NgClass } from "@angular/common";
import { Component, inject, Input, OnDestroy, OnInit } from "@angular/core";
import { MatSnackBar } from "@angular/material/snack-bar";
import { Router } from "@angular/router";
import { MESSAGE_DURATION_ERROR, PAD_LENGTH } from "@app/constants";
import { GameState } from "@common/constants";
import { GameCreationService } from "@app/services/game-creation/game-creation.service";
import { GameListService } from "@app/services/game-list/game-list.service";
import { MapEditorService } from "@app/services/map-editor/map-editor.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { Game } from "@common/interfaces/game";
import { PathRoute } from "@common/interfaces/route";
import { TranslateModule, TranslateService } from "@ngx-translate/core";
import {
  LucideAngularModule,
  Link,
  Lock,
  Globe,
  Settings,
  Check,
  Copy,
} from "lucide-angular";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { ServerToClientEvent } from "@common/socket.events";

@Component({
  selector: "app-game-list",
  standalone: true,
  imports: [CommonModule, NgClass, TranslateModule, LucideAngularModule],
  templateUrl: "./game-list.component.html",
  styleUrl: "./game-list.component.scss",
})
export class GameListComponent implements OnInit,OnDestroy {
  @Input() usingPage: string = "";
  games: Game[] = [];
  gameSelected: Game | null = null;
  showVisibilityMenu: string | null = null;
  gameState = GameState;

  readonly Link = Link;
  readonly Lock = Lock;
  readonly Globe = Globe;
  readonly Settings = Settings;
  readonly Check = Check;
  readonly Copy = Copy;

  private mapEditorService = inject(MapEditorService);

  constructor(
    private gameListService: GameListService,
    private snackBar: MatSnackBar,
    private router: Router,
    private gameCreationService: GameCreationService,
    private translate: TranslateService,
    private userAccountService: UserAccountService,
    private socketService: SocketCommunicationService
  ) {}

  get accountDetails() {
    return this.userAccountService.accountDetails();
  }

  selectGame(game: Game) {
    this.gameListService.setSelectedGame(this.usingPage, game, this.games);
  }

  getGames() {
    this.gameListService.getGames(this.usingPage).subscribe({
      next: (gamesFetched: Game[]) => {
        this.games = gamesFetched;
      },
    });
  }

  getTrimedDate(game: Game) {
    const date = new Date(game.lastModification);

    return (
      date.getFullYear() +
      "-" +
      String(date.getMonth() + 1).padStart(PAD_LENGTH, "0") +
      "-" +
      String(date.getDate()).padStart(PAD_LENGTH, "0") +
      " " +
      String(date.getHours()).padStart(PAD_LENGTH, "0") +
      ":" +
      String(date.getMinutes()).padStart(PAD_LENGTH, "0")
    );
  }

  ngOnInit() {
    this.getGames();

    this.socketService.on(ServerToClientEvent.MapsListUpdated, () => {
      this.getGames();
    });
  }

  ngOnDestroy() {
    this.socketService.off(ServerToClientEvent.MapsListUpdated);
  }

  deleteGame(game: Game) {
    this.gameListService.deleteGame(game).subscribe({
      next: (result: boolean) => {
        if (!result) {
          this.showErrorMessage();
        }
      },
    });
  }

  duplicateGame(game: Game) {
    this.gameListService.duplicateGame(game).subscribe({
      next: (result: boolean) => {
        if (!result) {
          this.showErrorMessage();
        }
      },
    });
  }

  toggleGameStateMenu(event: Event, gameId: string): void {
    event.stopPropagation(); // Empêche la sélection du jeu
    this.showVisibilityMenu =
      this.showVisibilityMenu === gameId ? null : gameId;
  }

  changeGameState(event: Event, game: Game, state: GameState): void {
    event.stopPropagation(); // Empêche la sélection du jeu
    this.showVisibilityMenu = null; // Fermer le menu
    this.gameListService.changeGameState(game, state).subscribe({
      next: (result: boolean) => {
        if (!result) {
          this.showErrorMessage();
        }
      },
    });
  }
  showErrorMessage() {
    this.snackBar.open(
      this.translate.instant("MANAGE_GAME.GAME_ALREADY_DELETED"),
      this.translate.instant("DIALOG.CLOSE"),
      {
        duration: MESSAGE_DURATION_ERROR,
      }
    );
  }

  editGame(game: Game) {
    this.gameCreationService.isModifiable = true;
    this.mapEditorService.setMapToEdit(game);
    this.gameCreationService.setSelectedSize(
      this.gameCreationService.convertMapDimension(game)
    );
    this.gameCreationService.isNewGame = false;
    this.gameCreationService.loadedTiles = game.tiles;
    this.gameCreationService.loadedObjects = game.itemPlacement;

    this.gameCreationService.loadedMapName = game.name;
    this.gameCreationService.loadedMapDescription = game.description;
    this.gameCreationService.loadedMapState =
      game.state as unknown as GameState;
    this.gameCreationService.loadedMapCreatorId = game.creatorId!;

    this.selectGame(game);

    this.router.navigate([PathRoute.EditGame]);
  }

  refreshGameList() {
    this.gameListService.getAllGames().subscribe((games) => {
      this.games = games;
    });
  }
}
