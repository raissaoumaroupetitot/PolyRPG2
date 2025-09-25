import { CommonModule } from "@angular/common";
import { Component, ElementRef, HostListener, ViewChild, Input, Output, EventEmitter } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X } from "lucide-angular";
import { ChannelListComponent } from "../channel-list/channel-list.component";
// import {
//     Channel,
//     FRIEND_REQUESTS,
//     FRIENDS,
// } from "@app/temp-friends-and-channels-constants";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import {
    Channel,
} from "@app/temp-friends-and-channels-constants";
import { GlobalChatBoxComponent } from "@app/components/global-chat-box/global-chat-box.component";
import { UserAccount } from "@common/interfaces/user-account";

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
export class FriendsBarComponent {
    @Input() isOpen = false;
    @Input() activeTab: "friends" | "chatRooms" = "friends";
    @Output() tabChanged = new EventEmitter<"friends" | "chatRooms">();
    @Output() barClosed = new EventEmitter<void>();
    
    @ViewChild('dialogContainer', { static: false }) dialogContainer!: ElementRef;
        
    isSearchDialogOpen = false;
    selectedChannel: Channel | null = null;

    readonly Search = Search;
    readonly X = X;
    readonly UserListType = UserListType;

    // TODO: Replace with real values
    // friends = FRIENDS;
    // friendRequests = FRIEND_REQUESTS;

    users: UserAccount[] = [];
    friends: UserAccount[] = [];
    friendRequests: UserAccount[] = [];

    constructor(private elRef: ElementRef, private userAccountService: UserAccountService) {}

    async ngOnInit() {
        try {
            const friendRequestsResponse = await this.userAccountService.getFriendRequests();
            if (friendRequestsResponse) { // ensure it's not undefined
                this.friendRequests = friendRequestsResponse.friendRequests;
                //console.log(this.friendRequests);
            }

            const usersResponse = await this.userAccountService.getAllUsers();
            if (usersResponse) { // ensure it's not undefined
                this.users = usersResponse.users;
                //console.log(this.users);
            }

            const friendsResponse = await this.userAccountService.getFriends();
            if (friendsResponse ) { // ensure it's not undefined
                this.friends = friendsResponse.friends;
                console.log("friends: "+this.friends);
            }
        } catch (err) {
            console.error("Failed to fetch users:", err);
        }
    }

    setActiveTab(tab: "friends" | "chatRooms") {
        this.activeTab = tab;
        this.tabChanged.emit(tab);
        
        if (tab === 'friends') {
            this.selectedChannel = null;
        } else if (tab === 'chatRooms') {
            // TODO: TEMP - Auto-select General channel when switching to channels tab
            this.selectedChannel = { id: 1, name: "General", isRemovable: false };
        }
    }

    closeSidebar(){
        this.barClosed.emit();
        this.selectedChannel = null;
    }

    openDialogType: UserListType = UserListType.None;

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
    }

    onChannelSelected(channel: Channel) {
        this.selectedChannel = channel;
    }

    @HostListener("document:click", ["$event"])
    onClickOutside(event: MouseEvent) {
        const target = event.target as HTMLElement;
        
        const clickedInside = this.elRef.nativeElement.contains(target);
        const clickedHeaderButton = target.closest('.friends-button') || target.closest('.chat-button');
        
        if (!clickedInside && !clickedHeaderButton) {
            if (this.isOpen || this.selectedChannel) {
                this.barClosed.emit();
                this.selectedChannel = null;
            }
        }
    }
}