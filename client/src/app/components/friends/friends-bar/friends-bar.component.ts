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
    OnChanges,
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

export enum UserListType {
    Friends = "friends",
    SearchResults = "searchResults",
    IncomingRequests = "incomingRequests",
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
export class FriendsBarComponent implements OnInit, OnChanges, OnDestroy {
    @Input() isOpen = false;
    @Input() activeTab: "friends" | "chatRooms" = "friends";
    @Output() tabChanged = new EventEmitter<"friends" | "chatRooms">();
    @Output() barClosed = new EventEmitter<void>();

    @ViewChild("dialogContainer", { static: false })
    dialogContainer!: ElementRef;

    isSearchDialogOpen = false;
    selectedChannel: Channel | null = null;
    openDialogType: UserListType = UserListType.None;

    readonly Search = Search;
    readonly X = X;
    readonly UserListType = UserListType;

    private searchTimeout: any;

    private currentSearchTerm = '';

    get users(): UserAccount[] {
        const friendIds = this.friends.map((f) => f.uid);
        const requestIds = this.friendRequests.map((r) => r.uid);
        const selfId = this.userAccountService.accountDetails().uid;

        let filteredUsers = this.userAccountService.allUsers.filter(
            (user) =>
                !friendIds.includes(user.uid) 
            && !requestIds.includes(user.uid)
            && !selfId.includes(user.uid)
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

    get displayedUsers(): UserAccount[] {
        switch (this.openDialogType) {
            case UserListType.Friends:
                return this.friends;
            case UserListType.SearchResults:
                return this.searchResults;
            case UserListType.IncomingRequests:
                return this.friendRequests;
            default:
                return [];
        }
    }

    private subscriptions: Subscription[] = [];
    private socketInitialized = false;

    constructor(
        private elRef: ElementRef,
        private userAccountService: UserAccountService
    ) {}

    ngOnInit() {
        if (this.isOpen && !this.socketInitialized) {
            this.initializeSocketConnection();
        }

        this.setupNotificationListeners();
    }

    ngOnChanges() {
        if (this.isOpen && !this.socketInitialized) {
            console.log("Sidebar opened - initializing socket connection...");
            this.initializeSocketConnection();
        }
    }

    private initializeSocketConnection() {
        console.log("Initializing socket connection...");
        this.userAccountService.initializeAndLoadData();
        this.socketInitialized = true;
    }

    ngOnDestroy() {
        this.subscriptions.forEach((sub) => sub.unsubscribe());
        this.userAccountService.removeSocketListeners();
        this.socketInitialized = false;
        
        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }
    }

    private setupNotificationListeners() {
        this.subscriptions.push(
            this.userAccountService.friendRequestReceived$.subscribe((data) => {
                this.showNotification(
                    `${data.senderInfo.username} vous a envoyé une demande d'ami`
                );
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRequestAccepted$.subscribe((data) => {
                this.showNotification(
                    `${data.accepterInfo.username} a accepté votre demande d'ami`
                );
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendRemoved$.subscribe((data) => {
                this.showNotification(
                    `${data.removedByInfo.username} vous a retiré de ses amis`
                );
            })
        );

        this.subscriptions.push(
            this.userAccountService.friendStatusChanged$.subscribe((data) => {
                const friend = this.friends.find(
                    (f) => f.uid === data.friendUid
                );
                if (friend) {
                    console.log(
                        `Friend ${friend.username} is now ${
                            data.isOnline ? "online" : "offline"
                        }`
                    );
                }
            })
        );
    }

    private showNotification(message: string) {
        console.log("Notification:", message);

        if (Notification.permission === "granted") {
            new Notification("DiscoRD", { body: message });
        }
    }

    searchUsers(searchTerm: string) {
        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }

        this.searchTimeout = setTimeout(() => {
            this.currentSearchTerm = searchTerm.trim();
            console.log('Searching for:', this.currentSearchTerm);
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