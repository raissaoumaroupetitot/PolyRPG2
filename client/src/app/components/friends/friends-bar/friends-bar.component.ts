// import { CommonModule } from "@angular/common";
// import { Component } from "@angular/core";
// import { UserListComponent } from "../user-list/user-list.component";
// import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
// import { LucideAngularModule, Search, X, UsersRound } from "lucide-angular";
// import { ChannelListComponent, Channel } from "../channel-list/channel-list.component";
// import { ChatBoxComponent } from "@app/components/chat-box/chat-box.component";

// export interface TempUser {
//   id: number;
//   username: string;
//   profilePicture: string;
// }

// export enum UserListType {
//   Friends = 'friends',
//   SearchResults = 'searchResults',
//   IncomingRequests = 'incomingRequests',
//   None = 'None',
// }

// @Component({
//   selector: "app-friends-bar",
//   standalone: true,
//   imports: [CommonModule, UserListComponent, UserSearchDialogComponent, LucideAngularModule, ChannelListComponent, ChatBoxComponent],
//   templateUrl: "./friends-bar.component.html",
//   styleUrls: ["./friends-bar.component.scss"],
// })
// export class FriendsBarComponent {
//   isOpen = false;
//   isSearchDialogOpen = false;
//   activeTab: 'friends' | 'chatRooms' = 'friends';
//   selectedChannel: Channel | null = null;

//   readonly Search = Search;
//   readonly X = X;
//   readonly UserListType = UserListType;
//   readonly UsersRound = UsersRound;

//   toggle() {
//     this.isOpen = !this.isOpen;
//   }

//   setActiveTab(tab: 'friends' | 'chatRooms') {
//     this.activeTab = tab;
//     // Clear selected channel when switching tabs
//     // if (tab !== 'chatRooms') {
//     //   this.selectedChannel = null;
//     // }
//   }

//   openDialogType: UserListType = UserListType.None;

//   openSearchDialog() {
//     this.openDialogType = UserListType.SearchResults;
//     this.isSearchDialogOpen = true;
//   }

//   openFriendRequestsDialog() {
//     this.openDialogType = UserListType.IncomingRequests;
//     this.isSearchDialogOpen = true;
//   }

//   closeSearchDialog() {
//     this.isSearchDialogOpen = false;
//     this.openDialogType = UserListType.None;
//   }

//   onChannelSelected(channel: Channel) {
//     this.selectedChannel = channel;
//   }

//   friends: TempUser[] = [
//     {
//       id: 1,
//       username: "Messi",
//       profilePicture: "./assets/images/characters/Artemis.webp",
//     },
//     {
//       id: 2,
//       username: "Ronaldo",
//       profilePicture: "./assets/images/characters/Hera.webp",
//     },
//     {
//       id: 3,
//       username: "Neymar",
//       profilePicture: "./assets/images/characters/Aphrodite.webp",
//     },
//     {
//       id: 4,
//       username: "Pele",
//       profilePicture: "./assets/images/characters/Demeter.webp",
//     },
//     {
//       id: 5,
//       username: "Maradona",
//       profilePicture: "./assets/images/characters/Apollo.webp",
//     },
//     {
//       id: 6,
//       username: "Zidane",
//       profilePicture: "./assets/images/characters/Hermes.webp",
//     },
//   ];

//   friendRequests: TempUser[] = [
//     {
//       id: 0,
//       username: "Anthony",
//       profilePicture: "./assets/images/characters/Zeus.webp",
//     },
//     {
//       id: 100,
//       username: "Lukaku",
//       profilePicture: "./assets/images/characters/Athena.webp",
//     },
//     {
//       id: 101,
//       username: "Onana",
//       profilePicture: "./assets/images/characters/Poseidon.webp",
//     }
//   ];
// }

import { CommonModule } from "@angular/common";
import { Component } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X, UsersRound } from "lucide-angular";
import { ChannelListComponent, Channel } from "../channel-list/channel-list.component";
import { ChatBoxComponent } from "@app/components/chat-box/chat-box.component";

export interface TempUser {
  id: number;
  username: string;
  profilePicture: string;
}

export enum UserListType {
  Friends = 'friends',
  SearchResults = 'searchResults',
  IncomingRequests = 'incomingRequests',
  None = 'None',
}

@Component({
  selector: "app-friends-bar",
  standalone: true,
  imports: [CommonModule, UserListComponent, UserSearchDialogComponent, LucideAngularModule, ChannelListComponent, ChatBoxComponent],
  templateUrl: "./friends-bar.component.html",
  styleUrls: ["./friends-bar.component.scss"],
})
export class FriendsBarComponent {
  isOpen = false;
  isSearchDialogOpen = false;
  activeTab: 'friends' | 'chatRooms' = 'friends';
  selectedChannel: Channel | null = null;

  readonly Search = Search;
  readonly X = X;
  readonly UserListType = UserListType;
  readonly UsersRound = UsersRound;

  toggle() {
    this.isOpen = !this.isOpen;
  }

  setActiveTab(tab: 'friends' | 'chatRooms') {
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

  friends: TempUser[] = [
    {
      id: 1,
      username: "Messi",
      profilePicture: "./assets/images/characters/Artemis.webp",
    },
    {
      id: 2,
      username: "Ronaldo",
      profilePicture: "./assets/images/characters/Hera.webp",
    },
    {
      id: 3,
      username: "Neymar",
      profilePicture: "./assets/images/characters/Aphrodite.webp",
    },
    {
      id: 4,
      username: "Pele",
      profilePicture: "./assets/images/characters/Demeter.webp",
    },
    {
      id: 5,
      username: "Maradona",
      profilePicture: "./assets/images/characters/Apollo.webp",
    },
    {
      id: 6,
      username: "Zidane",
      profilePicture: "./assets/images/characters/Hermes.webp",
    },
  ];

  friendRequests: TempUser[] = [
    {
      id: 0,
      username: "Anthony",
      profilePicture: "./assets/images/characters/Zeus.webp",
    },
    {
      id: 100,
      username: "Lukaku",
      profilePicture: "./assets/images/characters/Athena.webp",
    },
    {
      id: 101,
      username: "Onana",
      profilePicture: "./assets/images/characters/Poseidon.webp",
    }
  ];

  onFriendChatSelected(friend: TempUser) {
    this.selectedChannel = {
      id: friend.id,
      name: friend.username,
      photo: friend.profilePicture
    } as Channel;
  }
}