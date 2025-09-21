import { CommonModule } from "@angular/common";
import { Component } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X, UsersRound } from "lucide-angular";
import {
    ChannelListComponent,
} from "../channel-list/channel-list.component";
import { TempUser, Channel, FRIEND_REQUESTS, FRIENDS } from "@app/temp-friends-and-channels-constants";
import { GlobalChatBoxComponent } from "@app/components/global-chat-box/global-chat-box.component";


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
        GlobalChatBoxComponent
    ],
    templateUrl: "./friends-bar.component.html",
    styleUrls: ["./friends-bar.component.scss"],
})
export class FriendsBarComponent {
    isOpen = false;
    isSearchDialogOpen = false;
    activeTab: "friends" | "chatRooms" = "friends";
    selectedChannel: Channel | null = null;

    readonly Search = Search;
    readonly X = X;
    readonly UserListType = UserListType;
    readonly UsersRound = UsersRound;

    // TODO: Replace with real values
    friends = FRIENDS;
    friendRequests = FRIEND_REQUESTS;

    toggle() {
        this.isOpen = !this.isOpen;
    }

    setActiveTab(tab: "friends" | "chatRooms") {
        this.activeTab = tab;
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

    onFriendChatSelected(friend: TempUser) {
        this.selectedChannel = {
            id: friend.id,
            name: friend.username,
            photo: friend.profilePicture,
        } as Channel;
    }
}
