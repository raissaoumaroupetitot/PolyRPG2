import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { environment } from "src/environments/environment";
import { UserAccount } from "@common/interfaces/user-account";
import { ClientToServerEvent, ServerToClientEvent } from "@common/socket.events";
import { BehaviorSubject, Subject, firstValueFrom } from "rxjs";

@Injectable({
    providedIn: "root",
})
export class UserAccountService {
    readonly accountDetails: any = signal(null);
    private userURL: string = `${environment.serverUrl}/user`;
    private listenersInitialized = false;

    private friendsSource = new BehaviorSubject<UserAccount[]>([]);
    private friendRequestsSource = new BehaviorSubject<UserAccount[]>([]);
    private onlineFriendsSource = new BehaviorSubject<UserAccount[]>([]);
    private searchResultsSource = new BehaviorSubject<UserAccount[]>([]);
    private allUsersSource = new BehaviorSubject<UserAccount[]>([]);

    friends$ = this.friendsSource.asObservable();
    friendRequests$ = this.friendRequestsSource.asObservable();
    onlineFriends$ = this.onlineFriendsSource.asObservable();
    searchResults$ = this.searchResultsSource.asObservable();
    allUsers$ = this.allUsersSource.asObservable();

    private friendRequestReceivedSource = new Subject<{ senderUid: string; senderInfo: UserAccount }>();
    private friendRequestAcceptedSource = new Subject<{ accepterUid: string; accepterInfo: UserAccount }>();
    private friendRemovedSource = new Subject<{ removedByUid: string; removedByInfo: UserAccount }>();
    private friendStatusChangedSource = new Subject<{ friendUid: string; isOnline: boolean }>();

    friendRequestReceived$ = this.friendRequestReceivedSource.asObservable();
    friendRequestAccepted$ = this.friendRequestAcceptedSource.asObservable();
    friendRemoved$ = this.friendRemovedSource.asObservable();
    friendStatusChanged$ = this.friendStatusChangedSource.asObservable();

    get friends(): UserAccount[] {
        return this.friendsSource.value;
    }

    get friendRequests(): UserAccount[] {
        return this.friendRequestsSource.value;
    }

    get onlineFriends(): UserAccount[] {
        return this.onlineFriendsSource.value;
    }

    get allUsers(): UserAccount[] {
        return this.allUsersSource.value;
    }

  constructor(
    private authService: FireAuthService,
    private http: HttpClient,
    private socketService: SocketCommunicationService
  ) {
    effect(() => {
      const user = this.authService.currentUserSignal();
      if (user) {
        this.fetchAccountDetails();
      }
    });
  }

    async getAccountDetails() {
        return this.accountDetails;
    }

    async isUserConnected() {
        return this.authService.isUserConnected();
    }

  async fetchAccountDetails() {
      const token = await this.authService.getToken();
      const response: any = await firstValueFrom(
        this.http.get(`${this.userURL}/infos`, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        })
      );
      console.log("signin successful!");
      this.accountDetails.set(response.user);
  }

  async signOut(): Promise<void> {
    try {
      const token = await this.authService.getToken();
      await firstValueFrom(
        this.http.post(`${this.userURL}/signout`, null, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        })
      );
      console.log("signout successful!");
      await this.authService.signOut();
      this.socketService.disconnect();
      this.accountDetails.set(null);
    } catch (error) {
      console.error("Sign-out failed:", error);
      throw error;
    }
  }

  async signIn(email: string, password: string): Promise<void> {
      await this.authService.signInWithEmailAndPassword(email, password);
      await this.fetchAccountDetails();
  }

  async signUp(
    email: string,
    password: string,
    username: string,
    avatarURL: string
  ): Promise<void> {
      const response: any = await firstValueFrom(
        this.http.post(`${this.userURL}/signup`, {
          email,
          password,
          username,
          avatarURL,
        })
      );
      console.log("signup successful!");
      await this.authService.signInWithCustomToken(response.token);
      this.accountDetails.set(response.user);
    }

  async deleteUserAccount(): Promise<void> {
      const token = await this.authService.getToken();
      await firstValueFrom(
        this.http.delete(`${this.userURL}/deleteAccount`, {
          headers: new HttpHeaders({
            Authorization: `Bearer ${token}`,
          }),
        })
      );
      console.log("delete successful!");
      await this.authService.signOut();
      this.socketService.disconnect();
      this.accountDetails.set(null);
  }
}
