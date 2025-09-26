// import { HttpClient, HttpHeaders } from "@angular/common/http";
// import { Injectable, signal, effect } from "@angular/core";
// import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
// import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
// import { environment } from "src/environments/environment";
// import { UserAccount } from "@common/interfaces/user-account";
// import { ClientToServerEvent, ServerToClientEvent } from "@common/socket.events";
// import { BehaviorSubject, Subject } from "rxjs";

// @Injectable({
//     providedIn: "root",
// })
// export class UserAccountService {
//     readonly accountDetails: any = signal(null);
//     private userURL: string = `${environment.serverUrl}/user`;

//     // Reactive state management
//     private friendsSource = new BehaviorSubject<UserAccount[]>([]);
//     private friendRequestsSource = new BehaviorSubject<UserAccount[]>([]);
//     private onlineFriendsSource = new BehaviorSubject<UserAccount[]>([]);
//     private searchResultsSource = new BehaviorSubject<UserAccount[]>([]);
//     private allUsersSource = new BehaviorSubject<UserAccount[]>([]);

//     // Public observables
//     friends$ = this.friendsSource.asObservable();
//     friendRequests$ = this.friendRequestsSource.asObservable();
//     onlineFriends$ = this.onlineFriendsSource.asObservable();
//     searchResults$ = this.searchResultsSource.asObservable();
//     allUsers$ = this.allUsersSource.asObservable();

//     // Real-time notification subjects
//     private friendRequestReceivedSource = new Subject<{ senderUid: string; senderInfo: UserAccount }>();
//     private friendRequestAcceptedSource = new Subject<{ accepterUid: string; accepterInfo: UserAccount }>();
//     private friendRemovedSource = new Subject<{ removedByUid: string; removedByInfo: UserAccount }>();
//     private friendStatusChangedSource = new Subject<{ friendUid: string; isOnline: boolean }>();

//     // Public notification observables
//     friendRequestReceived$ = this.friendRequestReceivedSource.asObservable();
//     friendRequestAccepted$ = this.friendRequestAcceptedSource.asObservable();
//     friendRemoved$ = this.friendRemovedSource.asObservable();
//     friendStatusChanged$ = this.friendStatusChangedSource.asObservable();

//     // Current state accessors
//     get friends(): UserAccount[] {
//         return this.friendsSource.value;
//     }

//     get friendRequests(): UserAccount[] {
//         return this.friendRequestsSource.value;
//     }

//     get searchResults(): UserAccount[] {
//         return this.searchResultsSource.value;
//     }

//     get onlineFriends(): UserAccount[] {
//         return this.onlineFriendsSource.value;
//     }

//     get allUsers(): UserAccount[] {
//         return this.allUsersSource.value;
//     }

//     constructor(
//         private authService: FireAuthService,
//         private http: HttpClient,
//         private socketCommunicationService: SocketCommunicationService
//     ) {
//         effect(() => {
//             const user = this.authService.currentUserSignal();
//             if (user) {
//                 this.fetchAccountDetails();
//             }
//         });
//     }

//     // Initialize socket listeners (call this when socket connection is established)
//     initSocketListeners() {
//         // Data response listeners
//         this.socketCommunicationService.on(ServerToClientEvent.AllUsers, (users: UserAccount[]) => {
//             console.log('Received all users response:', users);
//             this.allUsersSource.next(users);
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.Friends, (friends: UserAccount[]) => {
//             this.friendsSource.next(friends);
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequests, (friendRequests: UserAccount[]) => {
//             this.friendRequestsSource.next(friendRequests);
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.OnlineFriends, (data: { friends: UserAccount[] }) => {
//             this.onlineFriendsSource.next(data.friends);
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.UserSearchResults, (data: { message: string; users: UserAccount[] }) => {
//             this.searchResultsSource.next(data.users);
//         });

//         // Real-time notification listeners
//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequestReceived, (data: { senderUid: string; senderInfo: UserAccount }) => {
//             this.friendRequestReceivedSource.next(data);
//             // Refresh friend requests list
//             this.getFriendRequests();
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequestAcceptedByUser, (data: { accepterUid: string; accepterInfo: UserAccount }) => {
//             this.friendRequestAcceptedSource.next(data);
//             // Refresh friends list
//             this.getFriends();
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.RemovedAsFriend, (data: { removedByUid: string; removedByInfo: UserAccount }) => {
//             this.friendRemovedSource.next(data);
//             // Refresh friends list
//             this.getFriends();
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendStatusChanged, (data: { friendUid: string; isOnline: boolean }) => {
//             this.friendStatusChangedSource.next(data);
//         });

//         // Success confirmation listeners
//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequestSent, (data: { receiverUid: string; result: any }) => {
//             console.log('Friend request sent successfully:', data);
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequestAccepted, (data: { requesterUid: string; result: any }) => {
//             console.log('Friend request accepted:', data);
//             this.getFriends();
//             this.getFriendRequests();
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendRequestRejected, (data: { requesterUid: string; result: any }) => {
//             console.log('Friend request rejected:', data);
//             this.getFriendRequests();
//         });

//         this.socketCommunicationService.on(ServerToClientEvent.FriendRemoved, (data: { friendUid: string; result: any }) => {
//             console.log('Friend removed:', data);
//             this.getFriends();
//         });

//         // Error handling
//         this.socketCommunicationService.on(ServerToClientEvent.ErrorMessage, (errorMessage: string) => {
//             console.error('User service socket error:', errorMessage);
//         });
//     }

//     // Remove socket listeners (call this when component is destroyed or service is cleaned up)
//     removeSocketListeners() {
//         this.socketCommunicationService.off(ServerToClientEvent.AllUsers);
//         this.socketCommunicationService.off(ServerToClientEvent.Friends);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendsUpdated);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequests);
//         this.socketCommunicationService.off(ServerToClientEvent.OnlineFriends);
//         this.socketCommunicationService.off(ServerToClientEvent.UserSearchResults);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequestReceived);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequestAcceptedByUser);
//         this.socketCommunicationService.off(ServerToClientEvent.RemovedAsFriend);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendStatusChanged);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequestSent);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequestAccepted);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRequestRejected);
//         this.socketCommunicationService.off(ServerToClientEvent.FriendRemoved);
//         this.socketCommunicationService.off(ServerToClientEvent.ErrorMessage);
//     }

//     // Socket-based methods
//     getAllUsers() {
//         console.log('Requesting all users via socket...');
//         this.socketCommunicationService.send(ClientToServerEvent.GetAllUsers);
//     }

//     sendFriendRequest(receiverUid: string) {
//         this.socketCommunicationService.send(ClientToServerEvent.SendFriendRequest, { receiverUid });
//     }

//     acceptFriendRequest(requesterUid: string) {
//         this.socketCommunicationService.send(ClientToServerEvent.AcceptFriendRequest, { requesterUid });
//     }

//     rejectFriendRequest(requesterUid: string) {
//         this.socketCommunicationService.send(ClientToServerEvent.RejectFriendRequest, { requesterUid });
//     }

//     getFriendRequests() {
//         this.socketCommunicationService.send(ClientToServerEvent.GetFriendRequests);
//     }

//     getFriends() {
//         this.socketCommunicationService.send(ClientToServerEvent.GetFriends);
//     }

//     removeFriend(friendUid: string) {
//         this.socketCommunicationService.send(ClientToServerEvent.RemoveFriend, { friendUid });
//     }

//     searchUsers(username: string) {
//         this.socketCommunicationService.send(ClientToServerEvent.SearchUsers, { username });
//     }

//     getOnlineFriends() {
//         this.socketCommunicationService.send(ClientToServerEvent.GetOnlineFriends);
//     }

//     // Utility methods
//     isUserOnline(userId: string): boolean {
//         return this.onlineFriends.some(friend => friend.uid === userId);
//     }

//     getFriendByUid(uid: string): UserAccount | undefined {
//         return this.friends.find(friend => friend.uid === uid);
//     }

//     // HTTP-based methods (keeping existing functionality)
//     async getAccountDetails() {
//         return this.accountDetails;
//     }

//     async isUserConnected() {
//         return this.authService.isUserConnected();
//     }

//     async fetchAccountDetails() {
//         const token = await this.authService.getToken();
//         await this.http
//             .get(`${this.userURL}/infos`, {
//                 headers: new HttpHeaders({
//                     Authorization: `Bearer ${token}`,
//                 }),
//             })
//             .subscribe({
//                 next: (response) => {
//                     console.log("signin successful!");
//                     const details = (response as any).user;
//                     this.accountDetails.set(details);
//                 },
//             });
//     }

//     async signOut(): Promise<void> {
//         const token = await this.authService.getToken();
//         this.http
//             .post(`${this.userURL}/signout`, null, {
//                 headers: new HttpHeaders({
//                     Authorization: `Bearer ${token}`,
//                 }),
//             })
//             .subscribe({
//                 next: async (response) => {
//                     console.log("signout successful!");
//                     await this.authService.signOut();
//                     this.accountDetails.set(null);
//                     // Clear socket state on signout
//                     this.clearSocketState();
//                 },
//             });
//     }

//     async signIn(email: string, password: string): Promise<void> {
//         await this.authService.signInWithEmailAndPassword(email, password);
//         await this.fetchAccountDetails();
//     }

//     async signUp(email: string, password: string, username: string, avatarURL: string) {
//         return this.http
//             .post(`${this.userURL}/signup`, {
//                 email,
//                 password,
//                 username,
//                 avatarURL,
//             })
//             .subscribe({
//                 next: (response) => {
//                     console.log("signup successful!");
//                     this.authService.signInWithCustomToken((response as any).token);
//                     const details = (response as any).user;
//                     this.accountDetails.set(details);
//                 },
//                 error: (error) => {
//                     throw new Error(
//                         `Érreur lors de la création du compte : ${error.message}`
//                     );
//                 },
//             });
//     }

//     async deleteUserAccount() {
//         const token = await this.authService.getToken();
//         return this.http
//             .delete(`${this.userURL}/deleteAccount`, {
//                 headers: new HttpHeaders({
//                     Authorization: `Bearer ${token}`,
//                 }),
//             })
//             .subscribe({
//                 next: async (response) => {
//                     console.log("delete successful!");
//                     await this.authService.signOut();
//                     this.accountDetails.set(null);
//                     // Clear socket state on account deletion
//                     this.clearSocketState();
//                 },
//             });
//     }

//     // Clear all socket state
//     private clearSocketState() {
//         this.friendsSource.next([]);
//         this.friendRequestsSource.next([]);
//         this.onlineFriendsSource.next([]);
//         this.searchResultsSource.next([]);
//         this.allUsersSource.next([]);
//     }

//     // Load initial data after socket connection
//     loadInitialData() {
//         this.getAllUsers();
//         this.getFriends();
//         this.getFriendRequests();
//         this.getOnlineFriends();
//     }
// }









import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { environment } from "src/environments/environment";
import { UserAccount } from "@common/interfaces/user-account";
import { ClientToServerEvent, ServerToClientEvent } from "@common/socket.events";
import { BehaviorSubject, Subject } from "rxjs";

@Injectable({
    providedIn: "root",
})
export class UserAccountService {
    readonly accountDetails: any = signal(null);
    private userURL: string = `${environment.serverUrl}/user`;
    private listenersInitialized = false;

    // Reactive state management
    private friendsSource = new BehaviorSubject<UserAccount[]>([]);
    private friendRequestsSource = new BehaviorSubject<UserAccount[]>([]);
    private onlineFriendsSource = new BehaviorSubject<UserAccount[]>([]);
    private searchResultsSource = new BehaviorSubject<UserAccount[]>([]);
    private allUsersSource = new BehaviorSubject<UserAccount[]>([]);

    // Public observables
    friends$ = this.friendsSource.asObservable();
    friendRequests$ = this.friendRequestsSource.asObservable();
    onlineFriends$ = this.onlineFriendsSource.asObservable();
    searchResults$ = this.searchResultsSource.asObservable();
    allUsers$ = this.allUsersSource.asObservable();

    // Real-time notification subjects
    private friendRequestReceivedSource = new Subject<{ senderUid: string; senderInfo: UserAccount }>();
    private friendRequestAcceptedSource = new Subject<{ accepterUid: string; accepterInfo: UserAccount }>();
    private friendRemovedSource = new Subject<{ removedByUid: string; removedByInfo: UserAccount }>();
    private friendStatusChangedSource = new Subject<{ friendUid: string; isOnline: boolean }>();

    // Public notification observables
    friendRequestReceived$ = this.friendRequestReceivedSource.asObservable();
    friendRequestAccepted$ = this.friendRequestAcceptedSource.asObservable();
    friendRemoved$ = this.friendRemovedSource.asObservable();
    friendStatusChanged$ = this.friendStatusChangedSource.asObservable();

    // Current state accessors
    get friends(): UserAccount[] {
        return this.friendsSource.value;
    }

    get friendRequests(): UserAccount[] {
        return this.friendRequestsSource.value;
    }

    get searchResults(): UserAccount[] {
        return this.searchResultsSource.value;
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
        private socketCommunicationService: SocketCommunicationService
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
        return this.socketCommunicationService.isSocketAlive?.() || false;
    }

    // Initialize socket listeners (call this when socket connection is established)
    initSocketListeners() {
        if (this.listenersInitialized) {
            console.log('Socket listeners already initialized, skipping...');
            return;
        }

        console.log('Initializing socket listeners...');

        // Data response listeners
        this.socketCommunicationService.on(ServerToClientEvent.AllUsers, (users: UserAccount[]) => {
            console.log('Received all users response:', users);
            this.allUsersSource.next(users);
        });

        this.socketCommunicationService.on(ServerToClientEvent.Friends, (friends: UserAccount[]) => {
            console.log('Received friends response:', friends);
            this.friendsSource.next(friends);
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendRequests, (friendRequests: UserAccount[]) => {
            console.log('Received friend requests response:', friendRequests);
            this.friendRequestsSource.next(friendRequests);
        });

        this.socketCommunicationService.on(ServerToClientEvent.OnlineFriends, (data: { friends: UserAccount[] }) => {
            console.log('Received online friends response:', data.friends);
            this.onlineFriendsSource.next(data.friends);
        });

        this.socketCommunicationService.on(ServerToClientEvent.UserSearchResults, (data: { message: string; users: UserAccount[] }) => {
            console.log('Received search results:', data.users);
            this.searchResultsSource.next(data.users);
        });

        // Real-time notification listeners
        this.socketCommunicationService.on(ServerToClientEvent.FriendRequestReceived, (data: { senderUid: string; senderInfo: UserAccount }) => {
            this.friendRequestReceivedSource.next(data);
            // Refresh friend requests list
            this.getFriendRequests();
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendRequestAcceptedByUser, (data: { accepterUid: string; accepterInfo: UserAccount }) => {
            this.friendRequestAcceptedSource.next(data);
            // Refresh friends list
            this.getFriends();
        });

        this.socketCommunicationService.on(ServerToClientEvent.RemovedAsFriend, (data: { removedByUid: string; removedByInfo: UserAccount }) => {
            this.friendRemovedSource.next(data);
            // Refresh friends list
            this.getFriends();
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendStatusChanged, (data: { friendUid: string; isOnline: boolean }) => {
            this.friendStatusChangedSource.next(data);
        });

        // Success confirmation listeners
        this.socketCommunicationService.on(ServerToClientEvent.FriendRequestSent, (data: { receiverUid: string; result: any }) => {
            console.log('Friend request sent successfully:', data);
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendRequestAccepted, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request accepted:', data);
            this.getFriends();
            this.getFriendRequests();
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendRequestRejected, (data: { requesterUid: string; result: any }) => {
            console.log('Friend request rejected:', data);
            this.getFriendRequests();
        });

        this.socketCommunicationService.on(ServerToClientEvent.FriendRemoved, (data: { friendUid: string; result: any }) => {
            console.log('Friend removed:', data);
            this.getFriends();
        });

        // Error handling
        this.socketCommunicationService.on(ServerToClientEvent.ErrorMessage, (errorMessage: string) => {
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

        this.socketCommunicationService.off(ServerToClientEvent.AllUsers);
        this.socketCommunicationService.off(ServerToClientEvent.Friends);
        this.socketCommunicationService.off(ServerToClientEvent.FriendsUpdated);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequests);
        this.socketCommunicationService.off(ServerToClientEvent.OnlineFriends);
        this.socketCommunicationService.off(ServerToClientEvent.UserSearchResults);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequestReceived);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequestAcceptedByUser);
        this.socketCommunicationService.off(ServerToClientEvent.RemovedAsFriend);
        this.socketCommunicationService.off(ServerToClientEvent.FriendStatusChanged);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequestSent);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequestAccepted);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRequestRejected);
        this.socketCommunicationService.off(ServerToClientEvent.FriendRemoved);
        this.socketCommunicationService.off(ServerToClientEvent.ErrorMessage);

        this.listenersInitialized = false;
    }

    // Socket-based methods with connection validation
    getAllUsers() {
        console.log('Requesting all users via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot request all users');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.GetAllUsers);
    }

    sendFriendRequest(receiverUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot send friend request');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.SendFriendRequest, { receiverUid });
    }

    acceptFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot accept friend request');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.AcceptFriendRequest, { requesterUid });
    }

    rejectFriendRequest(requesterUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot reject friend request');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.RejectFriendRequest, { requesterUid });
    }

    getFriendRequests() {
        console.log('Requesting friend requests via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friend requests');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.GetFriendRequests);
    }

    getFriends() {
        console.log('Requesting friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get friends');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.GetFriends);
    }

    removeFriend(friendUid: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot remove friend');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.RemoveFriend, { friendUid });
    }

    searchUsers(username: string) {
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot search users');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.SearchUsers, { username });
    }

    getOnlineFriends() {
        console.log('Requesting online friends via socket...');
        if (!this.isSocketConnected()) {
            console.error('Socket not connected, cannot get online friends');
            return;
        }
        this.socketCommunicationService.send(ClientToServerEvent.GetOnlineFriends);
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
        await this.http
            .get(`${this.userURL}/infos`, {
                headers: new HttpHeaders({
                    Authorization: `Bearer ${token}`,
                }),
            })
            .subscribe({
                next: (response) => {
                    console.log("signin successful!");
                    const details = (response as any).user;
                    this.accountDetails.set(details);
                },
            });
    }

    async signOut(): Promise<void> {
        const token = await this.authService.getToken();
        this.http
            .post(`${this.userURL}/signout`, null, {
                headers: new HttpHeaders({
                    Authorization: `Bearer ${token}`,
                }),
            })
            .subscribe({
                next: async (response) => {
                    console.log("signout successful!");
                    await this.authService.signOut();
                    this.accountDetails.set(null);
                    // Clear socket state on signout
                    this.clearSocketState();
                },
            });
    }

    async signIn(email: string, password: string): Promise<void> {
        await this.authService.signInWithEmailAndPassword(email, password);
        await this.fetchAccountDetails();
    }

    async signUp(email: string, password: string, username: string, avatarURL: string) {
        return this.http
            .post(`${this.userURL}/signup`, {
                email,
                password,
                username,
                avatarURL,
            })
            .subscribe({
                next: (response) => {
                    console.log("signup successful!");
                    this.authService.signInWithCustomToken((response as any).token);
                    const details = (response as any).user;
                    this.accountDetails.set(details);
                },
                error: (error) => {
                    throw new Error(
                        `Érreur lors de la création du compte : ${error.message}`
                    );
                },
            });
    }

    async deleteUserAccount() {
        const token = await this.authService.getToken();
        return this.http
            .delete(`${this.userURL}/deleteAccount`, {
                headers: new HttpHeaders({
                    Authorization: `Bearer ${token}`,
                }),
            })
            .subscribe({
                next: async (response) => {
                    console.log("delete successful!");
                    await this.authService.signOut();
                    this.accountDetails.set(null);
                    // Clear socket state on account deletion
                    this.clearSocketState();
                },
            });
    }

    // Clear all socket state
    private clearSocketState() {
        this.friendsSource.next([]);
        this.friendRequestsSource.next([]);
        this.onlineFriendsSource.next([]);
        this.searchResultsSource.next([]);
        this.allUsersSource.next([]);
    }
}