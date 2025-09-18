import { Component, effect } from "@angular/core";
import { MatDialog } from "@angular/material/dialog";
import { Router } from "@angular/router";
import { AccountSigninDialogComponent } from "@app/components/account/account-signin-dialog/account-signin-dialog.component";
import { AccountSignupDialogComponent } from "@app/components/account/account-signup-dialog/account-signup-dialog.component";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { PathRoute } from "@common/interfaces/route";

@Component({
  selector: "app-authentification-page",
  standalone: true,
  imports: [],
  templateUrl: "./authentification-page.component.html",
  styleUrl: "./authentification-page.component.scss",
})
export class AuthentificationPageComponent {
  constructor(
    private dialog: MatDialog,
    private router: Router,
    private userAccountService: UserAccountService
  ) {
     effect(() => {
      const user = this.userAccountService.accountDetails();
      if (user) {
        this.router.navigate([PathRoute.Home]);
      } 
    });
  }

  async signIn() {
    const dialogRef = this.dialog.open(AccountSigninDialogComponent, {
  panelClass: 'custom-dialog'
});
    dialogRef.afterClosed().subscribe({next:(success) => {
      if (success) this.router.navigate([PathRoute.Home]);
    }});}

  async signUp() {
    const dialogRef = this.dialog.open(AccountSignupDialogComponent, {
      panelClass: "custom-dialog",
    });
    dialogRef.afterClosed().subscribe({next:(success) => {
      if (success) this.router.navigate([PathRoute.Home]);
    }});
  }
}
