
import { CommonModule } from "@angular/common";
import { Component } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserSearchDialogComponent } from "../user-search-dialog/user-search-dialog.component";
import { LucideAngularModule, Search, X } from "lucide-angular";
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
}

@Component({
  selector: "app-friends-bar",
  standalone: true,
  imports: [CommonModule, UserListComponent, UserSearchDialogComponent, LucideAngularModule, ChatBoxComponent],
  templateUrl: "./friends-bar.component.html",
  styleUrls: ["./friends-bar.component.scss"],
})
export class FriendsBarComponent {
  isOpen = false;
  isSearchDialogOpen = false;

  
  readonly Search = Search;
  readonly X = X;
  readonly UserListType = UserListType;

  toggle() {
    this.isOpen = !this.isOpen;
  }

  openSearchDialog() {
    this.isSearchDialogOpen = true;
  }

  closeSearchDialog() {
    this.isSearchDialogOpen = false;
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
  ];

    friendRequests: TempUser[] = [
    {
      id: 0,
      username: "Anthony",
      profilePicture: "./assets/images/characters/Zeus.webp",
    }
  ];
}