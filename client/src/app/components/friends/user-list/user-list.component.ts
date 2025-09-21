import { Component, Input } from '@angular/core';
import { TempUser, UserListType } from '../friends-bar/friends-bar.component';
import { LucideAngularModule, UserRoundPlus, UserRoundMinus, Ban, Check, X } from "lucide-angular";
@Component({
  selector: 'app-user-list',
  standalone: true,
  imports: [LucideAngularModule],
  templateUrl: './user-list.component.html',
  styleUrl: './user-list.component.scss'
})
export class UserListComponent {
  @Input() users: TempUser[];
  @Input() userListType: UserListType;
  readonly UserRoundPlus = UserRoundPlus;
  readonly UserRoundMinus = UserRoundMinus;
  readonly Ban = Ban;
  readonly Check = Check;
  readonly X = X;
}
