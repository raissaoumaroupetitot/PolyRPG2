import { Component, Input } from "@angular/core";
import { MatDialog } from "@angular/material/dialog";
import { RouterLink } from "@angular/router";
import { AccountSigninDialogComponent } from "@app/components/account/account-signin-dialog/account-signin-dialog.component";
import { AccountSignupDialogComponent } from "@app/components/account/account-signup-dialog/account-signup-dialog.component";
//import { UserAccountService } from "@app/services/user-account/user-account.service";

@Component({
  selector: "app-header",
  standalone: true,
  imports: [RouterLink],
  templateUrl: "./header.component.html",
  styleUrls: ["./header.component.scss"],
})
export class HeaderComponent {
  @Input() title: string = "";
  isLoggedIn = false;
  username = "";

  constructor(
    //private userAccountService: UserAccountService,
    private dialog: MatDialog
  ) {
    this.loadUser();
  }

  loadUser() {
    const details: any = null;
    // await this.userAccountService.getAccountDetails();
    if (details) {
      this.isLoggedIn = true;
      this.username = details.username;
    }
  }

  async signIn() {
    const dialogRef = this.dialog.open(AccountSigninDialogComponent);
    dialogRef.afterClosed().subscribe((success) => {
      if (success) console.log("Connexion reussie");
      this.loadUser();
    });
  }

  async signUp() {
    const dialogRef = this.dialog.open(AccountSignupDialogComponent);
    dialogRef.afterClosed().subscribe((success) => {
      if (success) console.log("Connexion reussie");
      this.loadUser();
    });
  }

  async signOut() {
    //  await this.userAccountService.signOut();
    this.isLoggedIn = false;
    this.username = "";
  }
}
