import { CommonModule } from "@angular/common";
import {
    Component,
    ElementRef,
    HostListener,
    ViewChild,
    Input,
    Output,
    EventEmitter,
    OnInit,
    OnDestroy,
} from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X } from "lucide-angular";
import { ChannelListComponent } from "../channel-list/channel-list.component";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { Channel } from "@app/temp-friends-and-channels-constants";
import { GlobalChatBoxComponent } from "@app/components/global-chat-box/global-chat-box.component";
import { UserAccount } from "@common/interfaces/user-account";
import { Subscription } from "rxjs";
import { FormsModule } from "@angular/forms";
import { MatSnackBar } from "@angular/material/snack-bar";

export enum UserListType {
    Friends = "friends",
    SearchResults = "searchResults",
    IncomingRequests = "incomingRequests",
    BlockedUsers = "blockedUsers",
    None = "None",
}

@Component({
    selector: "app-friends-bar",
    standalone: true,
    imports: [
        FormsModule,
        CommonModule,
        UserListComponent,
        UserSearchDialogComponent,
        LucideAngularModule,
        ChannelListComponent,
        GlobalChatBoxComponent,
    ],
    templateUrl: "./friends-bar.component.html",
    styleUrls: ["./friends-bar.component.scss"],
})
export class FriendsBarComponent implements OnInit, OnDestroy {
    @Input() isOpen = false;
    @Input() activeTab: "friends" | "chatRooms" = "friends";
    @Output() tabChanged = new EventEmitter<"friends" | "chatRooms">();
    @Output() barClosed = new EventEmitter<void>();

    @ViewChild("dialogContainer", { static: false })
    dialogContainer!: ElementRef;

    isSearchDialogOpen = false;
    isBlockedDialogOpen = false;

    selectedChannel: Channel | null = null;
    openDialogType: UserListType = UserListType.None;

    readonly Search = Search;
    readonly X = X;
    readonly UserListType = UserListType;

    private searchTimeout: any;
    private currentSearchTerm = '';
    private cachedUsers: UserAccount[] = [];
    private sentFriendRequests: Set<string> = new Set();

    get users(): UserAccount[] {
        const friendIds = this.friends.map((f) => f.uid);
        const requestIds = this.friendRequests.map((r) => r.uid);
        const blockedIds = this.blockedUsers.map((b) => b.uid);
        const selfId = this.userAccountService.accountDetails().uid;

        let filteredUsers = this.cachedUsers.filter(
            (user) =>
                !friendIds.includes(user.uid) 
            && !requestIds.includes(user.uid)
            && !blockedIds.includes(user.uid) 
            && !selfId.includes(user.uid)
            && !this.sentFriendRequests.has(user.uid)
        );

        if (this.currentSearchTerm.trim()) {
            const term = this.currentSearchTerm.toLowerCase();
            filteredUsers = filteredUsers.filter(user => 
                (user.username && user.username.toLowerCase().includes(term))
            );
        }

        return filteredUsers;
    }

    get friends(): UserAccount[] {
        return this.userAccountService.friends;
    }

    get friendRequests(): UserAccount[] {
        return this.userAccountService.friendRequests;
    }

    get searchResults(): UserAccount[] {
        return this.users;
    }

    get onlineFriends(): UserAccount[] {
        return this.userAccountService.onlineFriends;
    }

    get blockedUsers(): UserAccount[] {
        return this.userAccountService.blockedUsers;
    }

    get displayedUsers(): UserAccount[] {
        switch (this.openDialogType) {
            case UserListType.Friends:
                return this.friends;
            case UserListType.SearchResults:
                return this.searchResults;
            case UserListType.IncomingRequests:
                return this.friendRequests;
            case UserListType.BlockedUsers:
                return this.blockedUsers;
            default:
                return [];
        }
    }

    private subscriptions: Subscription[] = [];

    constructor(
        private elRef: ElementRef,
        private userAccountService: UserAccountService,
        private snackBar: MatSnackBar
    ) {}

    async ngOnInit() {
        this.setupNotificationListeners();
        this.setupDataUpdateListeners();
    }

    ngOnDestroy() {
        this.subscriptions.forEach((sub) => sub.unsubscribe());
        this.userAccountService.removeSocketListeners();
        
        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }
    }

    private setupDataUpdateListeners() {
        // Listen to all users updates
        this.subscriptions.push(
            this.userAccountService.allUsers$.subscribe((users) => {
                this.cachedUsers = [...users];
                // console.log('All users updated:', users.length);
            })
        );

        // Listen to friends updates to refresh the users list
        this.subscriptions.push(
            this.userAccountService.friends$.subscribe(() => {
                // Friends list changed, users getter will automatically filter
                // console.log('Friends list updated, refreshing users');
            })
        );

        // Listen to friend requests updates to refresh the users list
        this.subscriptions.push(
            this.userAccountService.friendRequests$.subscribe(() => {
                // Friend requests changed, users getter will automatically filter
                // console.log('Friend requests updated, refreshing users');
            })
        );

        // Listen for when friend requests are sent successfully
        this.subscriptions.push(
            this.userAccountService.friendRequestSent$.subscribe((data: { receiverUid: string }) => {
                // Add to sent requests to hide from users list
                this.sentFriendRequests.add(data.receiverUid);
                // console.log('Friend request sent, hiding user from list:', data.receiverUid);
            })
        );

        // Listen for when friend requests are accepted to remove from sent list
        this.subscriptions.push(
            this.userAccountService.friendRequestAccepted$.subscribe((data) => {
                // Remove from sent requests as they're now friends
                this.sentFriendRequests.delete(data.accepterInfo.uid);
            })
        );

        // Listen for when friend requests are rejected to remove from sent list
        this.subscriptions.push(
            this.userAccountService.friendRequestRejected$.subscribe((data: { requesterUid: string }) => {
                // Remove from sent requests so user can send again if needed
                this.sentFriendRequests.delete(data.requesterUid);
            })
        );
    }

    private setupDataUpdateListeners() {
        this.subscriptions.push(
            this.userAccountService.allUsers$.subscribe((users) => {
                this.cachedUsers = [...users];
                console.log('All users updated:', users.length);
            })
        );

        this.subscriptions.push(
            this.userAccountService.friends$.subscribe(() => {
                console.log('Friends list updated, refreshing users');
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequests$.subscribe(() => {
                console.log('Friend requests updated, refreshing users');
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequestSent$.subscribe((data: { receiverUid: string }) => {
                this.sentFriendRequests.add(data.receiverUid);
                console.log('Friend request sent, hiding user from list:', data.receiverUid);
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequestAccepted$.subscribe((data) => {
                this.sentFriendRequests.delete(data.accepterInfo.uid);
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequestRejected$.subscribe((data: { requesterUid: string }) => {
                this.sentFriendRequests.delete(data.requesterUid);
            })
        );

        this.subscriptions.push(
            this.userAccountService.blockedUsers$.subscribe((users) => {
                console.log('Blocked users updated:', users.length);
            })
        );

        this.subscriptions.push(
            this.userAccountService.userBlocked$.subscribe((data) => {
                this.snackBar.open('Utilisateur bloqué avec succès', 'Fermer', {
                    duration: 1500,
                });
            })
        );

        this.subscriptions.push(
            this.userAccountService.userUnblocked$.subscribe((data) => {
                this.snackBar.open('Utilisateur débloqué avec succès', 'Fermer', {
                    duration: 1500,
                });
            })
        );

        this.subscriptions.push(
            this.userAccountService.blockedByUser$.subscribe((data) => {
                this.snackBar.open('Un utilisateur vous a bloqué', 'Fermer', {
                    duration: 1500,
                });
            })
        );
    }

    private setupNotificationListeners() {
        this.subscriptions.push(
            this.userAccountService.friendRequestReceived$.subscribe((data) => {
                this.snackBar.open(`${data.senderInfo.username} vous a envoyé une demande d'ami`, 'Fermer', {
                    duration: 1500,
                });
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequestAccepted$.subscribe((data) => {
                this.snackBar.open(`${data.accepterInfo.username} a accepté votre demande d'ami`, 'Fermer', {
                    duration: 1500,
                });
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRemoved$.subscribe((data) => {
                this.snackBar.open(`${data.removedByInfo.username} vous a retiré de ses amis`, 'Fermer', {
                    duration: 1500,
                });
            })
        );
    }

    searchUsers(searchTerm: string) {
        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }

        this.searchTimeout = setTimeout(() => {
            this.currentSearchTerm = searchTerm.trim();
            // console.log('Searching for:', this.currentSearchTerm);
        }, 300);
    }

    setActiveTab(tab: "friends" | "chatRooms") {
        this.activeTab = tab;
        this.tabChanged.emit(tab);

        if (tab === "friends") {
            this.selectedChannel = null;
        } else if (tab === "chatRooms") {
            this.selectedChannel = {
                id: 1,
                name: "General",
                isRemovable: false,
            };
        }
    }

    closeSidebar() {
        this.barClosed.emit();
        this.selectedChannel = null;
    }

    openSearchDialog() {
        this.openDialogType = UserListType.SearchResults;
        this.isSearchDialogOpen = true;
    }

    openFriendRequestsDialog() {
        this.openDialogType = UserListType.IncomingRequests;
        this.isSearchDialogOpen = true;
    }

    closeSearchDialog() {
        this.isSearchDialogOpen = false;
        this.openDialogType = UserListType.None;
        
        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }
        
        this.currentSearchTerm = '';
    }

    openBlockedUsersDialog() {
        this.openDialogType = UserListType.BlockedUsers;
        this.isBlockedDialogOpen = true;
    }

    closeBlockedDialog() {
        this.isBlockedDialogOpen = false;
        this.openDialogType = UserListType.None;
    }

    onChannelSelected(channel: Channel) {
        this.selectedChannel = channel;
    }

    get hasFriendRequests(): boolean {
        return this.friendRequests.length > 0;
    }

    get friendRequestCount(): number {
        return this.friendRequests.length;
    }

    get onlineFriendCount(): number {
        return this.onlineFriends.length;
    }

    @HostListener("document:click", ["$event"])
    onClickOutside(event: MouseEvent) {
        const target = event.target as HTMLElement;

        const clickedInside = this.elRef.nativeElement.contains(target);
        const clickedHeaderButton =
            target.closest(".friends-button") || target.closest(".chat-button");

        if (!clickedInside && !clickedHeaderButton) {
            if (this.isOpen || this.selectedChannel) {
                this.barClosed.emit();
                this.selectedChannel = null;
            }
        }
    }
}
