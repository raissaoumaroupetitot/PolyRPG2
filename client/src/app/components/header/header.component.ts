import { CommonModule } from "@angular/common";
import { Component, Input, effect, signal } from "@angular/core";
import { Router } from "@angular/router";
import { MatDialog } from "@angular/material/dialog";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { PathRoute } from "@common/interfaces/route";
import { MatMenuModule } from "@angular/material/menu";
import { MatIconModule } from "@angular/material/icon";
import { ConfirmationDialogComponent } from "@app/components/confirmation-dialog/confirmation-dialog.component";
import { FriendsBarComponent } from "../friends/friends-bar/friends-bar.component";
@Component({
  selector: "app-header",
  standalone: true,
  imports: [CommonModule, MatMenuModule, MatIconModule, FriendsBarComponent],
  templateUrl: "./header.component.html",
  styleUrls: ["./header.component.scss"],
})
export class HeaderComponent {
  @Input() title: string = "";
  photoURL = () =>
    this.accountDetails?.avatarURL || "assets/default-avatar.png";
  menuOpen = signal(false);

  constructor(
    private dialog: MatDialog,
    private userAccountService: UserAccountService,
    private router: Router
  ) {
    effect(() => {
      const user = this.userAccountService.accountDetails();
      if (!user) {
        this.router.navigate([PathRoute.SignUp]);
      }
    });
  }

  get accountDetails() {
    return this.userAccountService.accountDetails();
  }

  async signOut() {
    await this.userAccountService.signOut();
    this.menuOpen.set(false);
  }

  async deleteUserAccount() {
    this.dialog.open(ConfirmationDialogComponent, {
      data: {
        title: "Supprimer compte",
        message: "Voulez-vous vraiment supprimer ce compte?",
        onAgreed: await this.userAccountService.deleteUserAccount.bind(this.userAccountService),
      },
    });
  }

  toggleMenu() {
    this.menuOpen.set(!this.menuOpen());
  }
}
