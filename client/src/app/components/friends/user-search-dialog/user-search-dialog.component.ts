import { Component, EventEmitter, Output } from '@angular/core';
import { UserListComponent } from "../user-list/user-list.component";
import { TempUser, UserListType } from '../friends-bar/friends-bar.component';

@Component({
  selector: 'app-user-search-dialog',
  standalone: true,
  imports: [UserListComponent],
  templateUrl: './user-search-dialog.component.html',
  styleUrl: './user-search-dialog.component.scss'
})
export class UserSearchDialogComponent {
  @Output() close = new EventEmitter<void>();
  readonly UserListType = UserListType;
    users: TempUser[] = [
      {
        id: 4,
        username: "Haaland",
        profilePicture: "./assets/images/characters/Artemis.webp",
      },
      {
        id: 5,
        username: "Mbappe",
        profilePicture: "./assets/images/characters/Hera.webp",
      },
      {
        id: 6,
        username: "Lamine Yamal",
        profilePicture: "./assets/images/characters/Aphrodite.webp",
      },
    ];

  // Call this method when you want to close the dialog
  onClose() {
    this.close.emit();
  }
}