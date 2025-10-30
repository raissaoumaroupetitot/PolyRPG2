import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable } from "@angular/core";
import { Game } from "@common/interfaces/game";
import { BehaviorSubject, Observable, of, from } from "rxjs";
import { catchError, map, switchMap } from "rxjs/operators";
import { environment } from "src/environments/environment";
import { FireAuthService } from "../user-account/fire-auth/fire-auth.service";
import { GameState } from "@common/constants";

@Injectable({
  providedIn: "root",
})
export class GameListService {
  selectedGameSubject = new BehaviorSubject<Game | null>(null);
  chosenGameSubject = new BehaviorSubject<Game | null>(null);
  private allMapsApiUrl = `${environment.serverUrl}/maps`;
  private visibleMapsUrl = `${this.allMapsApiUrl}/visible`;
  private duplicateMapUrl = `${this.allMapsApiUrl}/duplicate`;

  constructor(
    private http: HttpClient,
    private authService: FireAuthService
  ) {}

  getGames(usingPage: string): Observable<Game[]> {
    return usingPage === "game-list"
      ? this.getAllVisibleGames()
      : this.getAllGames();
  }

  getAllVisibleGames(): Observable<Game[]> {
    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        return this.http.get<Game[]>(this.visibleMapsUrl, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        });
      })
    );
  }

  getAllGames(): Observable<Game[]> {
    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        console.log("Getting all games...");
        console.log(token);
        return this.http.get<Game[]>(this.allMapsApiUrl, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        });
      })
    );
  }

  setSelectedGame(usingPage: string, game: Game, games: Game[]) {
    if (usingPage === "game-list") {
      if (game.isSelected) {
        this.deselectGame(games);
      } else {
        this.selectGame(game, games);
      }
    }
  }

  selectGame(game: Game, games: Game[]) {
    this.deselectGame(games);
    this.selectedGameSubject.next(game);
    game.isSelected = true;
  }

  deselectGame(games: Game[]) {
    this.selectedGameSubject.next(null);
    games.forEach((game) => (game.isSelected = false));
  }

  performChangeVisibility(game: Game): Observable<boolean> {
    const newVisibleValue = !game.visible;
    const url = `${this.allMapsApiUrl}/${game._id}`;
    const updateData = { visible: newVisibleValue };

    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        return this.http.patch<Game>(url, updateData, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        });
      }),
      map((updatedGame) => {
        game.visible = updatedGame.visible;
        return true;
      }),
      catchError(() => of(false))
    );
  }

  changeVisibility(game: Game): Observable<boolean> {
    return this.checkIfGameExists(game).pipe(
      switchMap((exists) =>
        exists ? this.performChangeVisibility(game) : of(false)
      )
    );
  }

  deleteGame(game: Game): Observable<boolean> {
    return this.checkIfGameExists(game).pipe(
      switchMap((exists) => (exists ? this.performDeleteGame(game) : of(false)))
    );
  }

  checkIfGameExists(game: Game): Observable<boolean> {
    return this.getAllGames().pipe(
      map((games: Game[]) => games.some((g) => g._id === game._id)),
      catchError(() => of(false))
    );
  }

  checkIfVisibleGameExists(game: Game): Observable<Game | null> {
    return this.getAllVisibleGames().pipe(
      map((games: Game[]) => games.find((g) => g._id === game._id) || null),
      catchError(() => of(null))
    );
  }

  private performDeleteGame(game: Game): Observable<boolean> {
    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        return this.http.delete<void>(`${this.allMapsApiUrl}/${game._id}`, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        });
      }),
      map(() => true),
      catchError(() => of(false))
    );
  }

  duplicateGame(game: Game): Observable<boolean> {
    return this.checkIfGameExists(game).pipe(
      switchMap((exists) =>
        exists ? this.performDuplicateGame(game) : of(false)
      )
    );
  }

  private performDuplicateGame(game: Game): Observable<boolean> {
    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        return this.http.post(
          `${this.duplicateMapUrl}/${game._id}`,
          {},
          {
            headers: new HttpHeaders({
              Authorization: `Bearer ${token}`,
            }),
          }
        );
      }),
      map(() => true),
      catchError(() => of(false))
    );
  }

  changeGameState(game: Game, gameState: GameState): Observable<boolean> {
    return this.checkIfGameExists(game).pipe(
      switchMap((exists) =>
        exists ? this.performChangeGameState(game, gameState) : of(false)
      )
    );
  }
  performChangeGameState(
    game: Game,
    gameState: GameState
  ): Observable<boolean> {
    const url = `${this.allMapsApiUrl}/${game._id}`;
    const updateData = { state: gameState };

    return from(this.authService.getToken()).pipe(
      switchMap((token) => {
        return this.http.patch<Game>(url, updateData, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        });
      }),
      map((updatedGame) => {
        game.state = gameState;
        return true;
      }),
      catchError(() => of(false))
    );
  }
}
