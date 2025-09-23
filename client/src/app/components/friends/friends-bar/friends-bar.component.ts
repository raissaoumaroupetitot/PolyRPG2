import { CommonModule } from "@angular/common";
import { Component, ElementRef, HostListener, ViewChild } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X, UsersRound } from "lucide-angular";
import { ChannelListComponent } from "../channel-list/channel-list.component";
import {
    Channel,
    FRIEND_REQUESTS,
    FRIENDS,
} from "@app/temp-friends-and-channels-constants";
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
        GlobalChatBoxComponent,
    ],
    templateUrl: "./friends-bar.component.html",
    styleUrls: ["./friends-bar.component.scss"],
})
export class FriendsBarComponent {
    @ViewChild("toggleBtn", { static: true }) toggleBtn!: ElementRef;
    @ViewChild('dialogContainer', { static: false }) dialogContainer!: ElementRef;
    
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

    constructor(private elRef: ElementRef) {}

    toggle(event: MouseEvent) {
        event.stopPropagation();
        this.isOpen = !this.isOpen;
        // TODO: TEMP
        this.selectedChannel = this.isOpen
            ? { id: 1, name: "General", isRemovable: false }
            : null;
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
@HostListener("document:click", ["$event"])
onClickOutside(event: MouseEvent) {
  const target = event.target as HTMLElement;

  const clickedInside = this.elRef.nativeElement.contains(target);
  const clickedToggle = this.toggleBtn?.nativeElement.contains(target);

  if (!clickedInside && !clickedToggle) {
    if (this.isOpen || this.selectedChannel) {
      this.isOpen = false;
      this.selectedChannel = null;
    }
  }
}
}
