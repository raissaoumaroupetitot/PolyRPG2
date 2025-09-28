import { Component } from "@angular/core";
import { MatDialog, MatDialogRef } from "@angular/material/dialog";
import { FormBuilder, Validators, ReactiveFormsModule } from "@angular/forms";
import { CommonModule } from "@angular/common";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";
import { MatButtonModule } from "@angular/material/button";
import { AccountSignupDialogComponent } from "@app/components/account/account-signup-dialog/account-signup-dialog.component";
import { HttpErrorResponse } from "@angular/common/http";
import { MatSlideToggleModule } from "@angular/material/slide-toggle";
@Component({
  selector: "app-account-signin-dialog",
  standalone: true,
  imports: [
    CommonModule,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
    MatSlideToggleModule,
  ],
  templateUrl: "./account-signin-dialog.component.html",
  styleUrl: "../../../../common/css/account-signup-signin-dialog.scss",
})
export class AccountSigninDialogComponent {
  showPassword = false;

  constructor(
    private dialogRef: MatDialogRef<AccountSigninDialogComponent>,
    private dialog: MatDialog,
    private userAccountService: UserAccountService,
    private fb: FormBuilder
  ) {}
  loading = false;
  error = "";
  form = this.fb.group({
    email: ["", [Validators.required, Validators.email]],
    password: ["", [Validators.required, Validators.pattern(/^\S*$/)]],
  });

  goToSignUp() {
    this.dialogRef.close();
    this.dialog.open(AccountSignupDialogComponent, {
      panelClass: "custom-dialog",
    });
  }

  async onSubmit() {
    this.error = "";
    this.loading = true;
    const { email, password } = this.form.value;
    console.log("userAccountService : signIn");
    try {
      await this.userAccountService
        .signIn(email!, password!)
        .then(() => {
          this.dialogRef.close(true);
        })
        .catch((errorResponse: HttpErrorResponse) => {
          this.error = errorResponse.error;
          throw errorResponse;
        });
    } catch (error) {
      this.error ||= "Email ou mot de passe invalide ou incorrect";
    }
    this.loading = false;
  }
}
