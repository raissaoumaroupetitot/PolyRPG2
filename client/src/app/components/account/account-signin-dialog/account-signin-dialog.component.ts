import { Component } from "@angular/core";
import { MatDialog, MatDialogRef } from "@angular/material/dialog";
import { FormBuilder, Validators, ReactiveFormsModule } from "@angular/forms";
import { CommonModule } from "@angular/common";
//import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";
import { MatButtonModule } from "@angular/material/button";
import { AccountSignupDialogComponent } from "@app/components/account/account-signup-dialog/account-signup-dialog.component";
@Component({
  selector: "app-account-signin-dialog",
  standalone: true,
  imports: [
    CommonModule,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
  ],
  templateUrl: "./account-signin-dialog.component.html",
  styleUrl: "./account-signin-dialog.component.scss",
})
export class AccountSigninDialogComponent {
  constructor(
    private dialogRef: MatDialogRef<AccountSigninDialogComponent>,
    private dialog: MatDialog,
    //private userAccountService:UserAccountService,
    private fb: FormBuilder
  ) {}
  loading = false;
  error = "";

  form = this.fb.group({
    email: ["", [Validators.required, Validators.email]],
    password: ["", Validators.required],
  });

  goToSignUp() {
    this.dialogRef.close();
    this.dialog.open(AccountSignupDialogComponent);
  }

  async onSubmit() {
    this.error = "";
    this.loading = true;
    //const { username, avatarURL } = this.form.value;
    try {
      //    await this.userAccountService.signIn(email!, password!);
      this.dialogRef.close(true); // succès
    } catch (err: any) {
      this.error = err?.message || "Erreur lors de l'authentification";
    } finally {
      this.loading = false;
    }
  }
}
