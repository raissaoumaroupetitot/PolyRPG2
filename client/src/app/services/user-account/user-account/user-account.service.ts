import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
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
    
    // New observables for real-time updates
    private friendRequestSentSource = new Subject<{ receiverUid: string; result: any }>();
    private friendRequestRejectedSource = new Subject<{ requesterUid: string; result: any }>();
    private friendRequestRejectedByUserSource = new Subject<{ rejecterUid: string }>();

    friendRequestReceived$ = this.friendRequestReceivedSource.asObservable();
    friendRequestAccepted$ = this.friendRequestAcceptedSource.asObservable();
    friendRemoved$ = this.friendRemovedSource.asObservable();
    friendStatusChanged$ = this.friendStatusChangedSource.asObservable();
    friendRequestSent$ = this.friendRequestSentSource.asObservable();
    friendRequestRejected$ = this.friendRequestRejectedSource.asObservable();
    friendRequestRejectedByUser$ = this.friendRequestRejectedByUserSource.asObservable();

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

    // Check if socket is connected
    private isSocketConnected(): boolean {
        // Assuming your SocketCommunicationService has a method to check connection status
        // Replace this with the actual method from your socket service
        return this.socketService.isSocketAlive?.() || false;
    }


    private _searchResults: UserAccount[] = [];

    setSearchResults(results: UserAccount[]): void {
        this._searchResults = results;
    }

    clearSearchResults(): void {
        this._searchResults = [];
    }

    get searchResults(): UserAccount[] {
      return this._searchResults;
  }

    // Initialize socket listeners (call this when socket connection is established)
    initSocketListeners() {
        if (this.listenersInitialized) {
            console.log('Socket listeners already initialized, skipping...');
            return;
        }

        console.log('Initializing socket listeners...');

        // Data response listeners
        this.socketService.on(ServerToClientEvent.AllUsers, (users: UserAccount[]) => {
            console.log('Received all users response:', users);
            this.allUsersSource.next(users);
        });

        this.socketService.on(ServerToClientEvent.Friends, (friends: UserAccount[]) => {
            console.log('Received friends response:', friends);
            this.friendsSource.next(friends);
        });

        this.socketService.on(ServerToClientEvent.FriendRequests, (friendRequests: UserAccount[]) => {
            console.log('Received friend requests response:', friendRequests);
            this.friendRequestsSource.next(friendRequests);
        });

        this.socketService.on(ServerToClientEvent.OnlineFriends, (data: { friends: UserAccount[] }) => {
            console.log('Received online friends response:', data.friends);
            this.onlineFriendsSource.next(data.friends);
        });

        this.socketService.on(ServerToClientEvent.UserSearchResults, (data: { message: string; users: UserAccount[] }) => {
            console.log('Received search results:', data.users);
            this.searchResultsSource.next(data.users);
        });

        // Real-time notification listeners
        this.socketService.on(ServerToClientEvent.FriendRequestReceived, (data: { senderUid: string; senderInfo: UserAccount }) => {
            this.friendRequestReceivedSource.next(data);
            // Refresh friend requests list
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRequestAcceptedByUser, (data: { accepterUid: string; accepterInfo: UserAccount }) => {
            this.friendRequestAcceptedSource.next(data);
            // Refresh friends list
            this.getFriends();
        });

        this.socketService.on(ServerToClientEvent.RemovedAsFriend, (data: { removedByUid: string; removedByInfo: UserAccount }) => {
            this.friendRemovedSource.next(data);
            // Refresh friends list
            this.getFriends();
        });

        this.socketService.on(ServerToClientEvent.FriendStatusChanged, (data: { friendUid: string; isOnline: boolean }) => {
            this.friendStatusChangedSource.next(data);
        });

        // Success confirmation listeners
        this.socketService.on(ServerToClientEvent.FriendRequestSent, (data: { receiverUid: string; result: any }) => {
            console.log('Friend request sent successfully:', data);
        });

        this.socketService.on(ServerToClientEvent.FriendRequestAccepted, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request accepted:', data);
            this.getFriends();
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRequestRejected, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request rejected:', data);
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRemoved, (data: { friendUid: string; result: any }) => {
            console.log('Friend removed:', data);
            this.getFriends();
        });

        // Error handling
        this.socketService.on(ServerToClientEvent.ErrorMessage, (errorMessage: string) => {
            console.error('User service socket error:', errorMessage);
        });

        this.listenersInitialized = true;
        console.log('Socket listeners initialized successfully');
    }

    // Remove socket listeners (call this when component is destroyed or service is cleaned up)
    removeSocketListeners() {
        if (!this.listenersInitialized) {
            return;
        }

        this.socketService.off(ServerToClientEvent.AllUsers);
        this.socketService.off(ServerToClientEvent.Friends);
        this.socketService.off(ServerToClientEvent.FriendsUpdated);
        this.socketService.off(ServerToClientEvent.FriendRequests);
        this.socketService.off(ServerToClientEvent.OnlineFriends);
        this.socketService.off(ServerToClientEvent.UserSearchResults);
        this.socketService.off(ServerToClientEvent.FriendRequestReceived);
        this.socketService.off(ServerToClientEvent.FriendRequestAcceptedByUser);
        this.socketService.off(ServerToClientEvent.RemovedAsFriend);
        this.socketService.off(ServerToClientEvent.FriendStatusChanged);
        this.socketService.off(ServerToClientEvent.FriendRequestSent);
        this.socketService.off(ServerToClientEvent.FriendRequestAccepted);
        this.socketService.off(ServerToClientEvent.FriendRequestRejected);
        this.socketService.off(ServerToClientEvent.FriendRemoved);
        this.socketService.off(ServerToClientEvent.ErrorMessage);

        this.listenersInitialized = false;
    }

    // Socket-based methods with connection validation
    getAllUsers() {
        console.log('Requesting all users via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot request all users');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetAllUsers);
    }

    sendFriendRequest(receiverUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot send friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.SendFriendRequest, { receiverUid });
    }

    acceptFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot accept friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.AcceptFriendRequest, { requesterUid });
    }

    rejectFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot reject friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.RejectFriendRequest, { requesterUid });
    }

    getFriendRequests() {
        console.log('Requesting friend requests via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friend requests');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetFriendRequests);
    }

    getFriends() {
        console.log('Requesting friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friends');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetFriends);
    }

    removeFriend(friendUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot remove friend');
            return;
        }
        this.socketService.send(ClientToServerEvent.RemoveFriend, { friendUid });
    }

    searchUsers(username: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot search users');
            return;
        }
        this.socketService.send(ClientToServerEvent.SearchUsers, { username });
    }

    getOnlineFriends() {
        console.log('Requesting online friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get online friends');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetOnlineFriends);
    }

    // Utility methods
    isUserOnline(userId: string): boolean {
        return this.onlineFriends.some(friend => friend.uid === userId);
    }

    getFriendByUid(uid: string): UserAccount | undefined {
        return this.friends.find(friend => friend.uid === uid);
    }

    // Load initial data after socket connection with retry logic
    loadInitialData() {
        console.log('Loading initial data...');
        
        if (!this.isSocketConnected()) {
            console.warn('Socket not connected, retrying in 1 second...');
            setTimeout(() => this.loadInitialData(), 1000);
            return;
        }

        console.log('Socket connected, requesting initial data...');
        this.getAllUsers();
        this.getFriends();
        this.getFriendRequests();
        this.getOnlineFriends();
    }

    // Initialize everything with proper sequencing
    initializeAndLoadData() {
        console.log('Initializing UserAccountService...');
        
        // First ensure socket listeners are set up
        this.initSocketListeners();
        
        // Then load data with a small delay
        setTimeout(() => {
            this.loadInitialData();
        }, 300);
    }

    // HTTP-based methods (keeping existing functionality)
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


      private isSocketConnected(): boolean {
        return this.socketService.isSocketAlive?.() || false;
    }


    private _searchResults: UserAccount[] = [];

    setSearchResults(results: UserAccount[]): void {
        this._searchResults = results;
    }

    clearSearchResults(): void {
        this._searchResults = [];
    }

    get searchResults(): UserAccount[] {
        return this._searchResults;
    }

    initSocketListeners() {
        if (this.listenersInitialized) {
            console.log('Socket listeners already initialized, skipping...');
            return;
        }

        // this.removeSocketListeners();
        console.log('Initializing socket listeners...');

        this.socketService.on(ServerToClientEvent.AllUsers, (users: UserAccount[]) => {
            console.log('Received all users response:', users);
            this.allUsersSource.next(users);
        });

        this.socketService.on(ServerToClientEvent.Friends, (friends: UserAccount[]) => {
            console.log('Received friends response:', friends);
            this.friendsSource.next(friends);
        });

        this.socketService.on(ServerToClientEvent.FriendRequests, (friendRequests: UserAccount[]) => {
            console.log('Received friend requests response:', friendRequests);
            this.friendRequestsSource.next(friendRequests);
        });

        this.socketService.on(ServerToClientEvent.OnlineFriends, (data: { friends: UserAccount[] }) => {
            console.log('Received online friends response:', data.friends);
            this.onlineFriendsSource.next(data.friends);
        });

        this.socketService.on(ServerToClientEvent.UserSearchResults, (users: UserAccount[] | { message: string; users: UserAccount[] }) => {
            const searchResults = Array.isArray(users) ? users : users.users;
            console.log('Received search results:', searchResults);
            this.searchResultsSource.next(searchResults);
        });

        this.socketService.on(ServerToClientEvent.FriendRequestReceived, (data: { senderUid: string; senderInfo: UserAccount }) => {
            this.friendRequestReceivedSource.next(data);
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRequestAcceptedByUser, (data: { accepterUid: string; accepterInfo: UserAccount }) => {
            this.friendRequestAcceptedSource.next(data);
            this.getFriends();
        });

        this.socketService.on(ServerToClientEvent.RemovedAsFriend, (data: { removedByUid: string; removedByInfo: UserAccount }) => {
            this.friendRemovedSource.next(data);
            this.getFriends();
        });

        this.socketService.on(ServerToClientEvent.FriendStatusChanged, (data: { friendUid: string; isOnline: boolean }) => {
            this.friendStatusChangedSource.next(data);
        });

        this.socketService.on(ServerToClientEvent.FriendRequestSent, (data: { receiverUid: string; result: any }) => {
            console.log('Friend request sent successfully:', data);
            this.friendRequestSentSource.next(data);
        });

        this.socketService.on(ServerToClientEvent.FriendRequestAccepted, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request accepted:', data);
            this.getFriends();
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRequestRejected, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request rejected:', data);
            this.friendRequestRejectedSource.next(data);
            this.getFriendRequests();
        });

        this.socketService.on(ServerToClientEvent.FriendRequestRejectedByUser, (data: { rejecterUid: string }) => {
            console.log('Friend request rejected by user:', data);
            this.friendRequestRejectedByUserSource.next(data);
        });

        this.socketService.on(ServerToClientEvent.FriendRemoved, (data: { friendUid: string; result: any }) => {
            console.log('Friend removed:', data);
            this.getFriends();
        });

        this.socketService.on(ServerToClientEvent.ErrorMessage, (errorMessage: string) => {
            console.error('User service socket error:', errorMessage);
        });

        this.listenersInitialized = true;
        console.log('Socket listeners initialized successfully');
    }

    removeSocketListeners() {
        if (!this.listenersInitialized) {
            return;
        }

        this.socketService.off(ServerToClientEvent.AllUsers);
        this.socketService.off(ServerToClientEvent.Friends);
        this.socketService.off(ServerToClientEvent.FriendsUpdated);
        this.socketService.off(ServerToClientEvent.FriendRequests);
        this.socketService.off(ServerToClientEvent.OnlineFriends);
        this.socketService.off(ServerToClientEvent.UserSearchResults);
        this.socketService.off(ServerToClientEvent.FriendRequestReceived);
        this.socketService.off(ServerToClientEvent.FriendRequestAcceptedByUser);
        this.socketService.off(ServerToClientEvent.RemovedAsFriend);
        this.socketService.off(ServerToClientEvent.FriendStatusChanged);
        this.socketService.off(ServerToClientEvent.FriendRequestSent);
        this.socketService.off(ServerToClientEvent.FriendRequestAccepted);
        this.socketService.off(ServerToClientEvent.FriendRequestRejected);
        this.socketService.off(ServerToClientEvent.FriendRequestRejectedByUser);
        this.socketService.off(ServerToClientEvent.FriendRemoved);
        this.socketService.off(ServerToClientEvent.ErrorMessage);

        this.listenersInitialized = false;
    }

    getAllUsers() {
        console.log('Requesting all users via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot request all users');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetAllUsers);
    }

    sendFriendRequest(receiverUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot send friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.SendFriendRequest, { receiverUid });
    }

    acceptFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot accept friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.AcceptFriendRequest, { requesterUid });
    }

    rejectFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot reject friend request');
            return;
        }
        this.socketService.send(ClientToServerEvent.RejectFriendRequest, { requesterUid });
    }

    getFriendRequests() {
        console.log('Requesting friend requests via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friend requests');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetFriendRequests);
    }

    getFriends() {
        console.log('Requesting friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friends');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetFriends);
    }

    removeFriend(friendUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot remove friend');
            return;
        }
        this.socketService.send(ClientToServerEvent.RemoveFriend, { friendUid });
    }

    searchUsers(username: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot search users');
            return;
        }
        this.socketService.send(ClientToServerEvent.SearchUsers, { username });
    }

    getOnlineFriends() {
        console.log('Requesting online friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get online friends');
            return;
        }
        this.socketService.send(ClientToServerEvent.GetOnlineFriends);
    }

    isUserOnline(userId: string): boolean {
        return this.onlineFriends.some(friend => friend.uid === userId);
    }

    getFriendByUid(uid: string): UserAccount | undefined {
        return this.friends.find(friend => friend.uid === uid);
    }

    loadInitialData() {
        console.log('Loading initial data...');

        if (!this.isSocketConnected()) {
            console.warn('Socket not connected, retrying in 1 second...');
            setTimeout(() => this.loadInitialData(), 1000);
            return;
        }

        console.log('Socket connected, requesting initial data...');
        this.getAllUsers();
        this.getFriends();
        this.getFriendRequests();
        this.getOnlineFriends();
    }

    initializeAndLoadData() {
        console.log('Initializing UserAccountService...');

        this.initSocketListeners();

        this.loadInitialData();
    }

    // private clearSocketState() {
    //     this.friendsSource.next([]);
    //     this.friendRequestsSource.next([]);
    //     this.onlineFriendsSource.next([]);
    //     this.searchResultsSource.next([]);
    //     this.allUsersSource.next([]);
    // }
}