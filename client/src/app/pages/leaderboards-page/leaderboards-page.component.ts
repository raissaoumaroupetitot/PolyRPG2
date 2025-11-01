import { Component } from '@angular/core';
import { HeaderComponent } from '@app/components/header/header.component';
import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';
import { UserAccount } from '@common/interfaces/user-account';

@Component({
  selector: 'app-leaderboards-page',
  standalone: true,
  imports: [HeaderComponent],
  templateUrl: './leaderboards-page.component.html',
  styleUrl: './leaderboards-page.component.scss'
})
export class LeaderboardsPageComponent {
  constructor(private userService: UserAccountService){}
  users: UserAccount[] = this.userService.allUsers

}
