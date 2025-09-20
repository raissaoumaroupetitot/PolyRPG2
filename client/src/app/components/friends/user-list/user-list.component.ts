import { Component, Input } from '@angular/core';
import { TempUser, UserListType } from '../friends-bar/friends-bar.component';
import { LucideAngularModule, UserRoundPlus } from "lucide-angular";
@Component({
  selector: 'app-user-list',
  standalone: true,
  imports: [LucideAngularModule],
  templateUrl: './user-list.component.html',
  styleUrl: './user-list.component.scss'
})
export class UserListComponent {
  @Input() friends: TempUser[];
  @Input() userListType: UserListType;
  readonly UserRoundPlus = UserRoundPlus;
}
