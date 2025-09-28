import { Component } from "@angular/core";
import { MatDialog, MatDialogRef } from "@angular/material/dialog";
import { FormBuilder, Validators, ReactiveFormsModule } from "@angular/forms";
import { CommonModule } from "@angular/common";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";
import { MatButtonModule } from "@angular/material/button";
import { AccountSigninDialogComponent } from "@app/components/account/account-signin-dialog/account-signin-dialog.component";
import { MatIconModule } from "@angular/material/icon";
import { TemporaryDialogComponent } from "@app/components/temporary-dialog/temporary-dialog.component";
import { HttpErrorResponse } from "@angular/common/http";
import { MatSlideToggleModule } from "@angular/material/slide-toggle";

@Component({
  selector: "app-account-signup-dialog",
  standalone: true,
  imports: [
    CommonModule,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
    MatIconModule,
    MatSlideToggleModule,
  ],
  templateUrl: "./account-signup-dialog.component.html",
  styleUrl: "../../../../common/css/account-signup-signin-dialog.scss",
})
export class AccountSignupDialogComponent {
  showPassword = false;

  constructor(
    private dialogRef: MatDialogRef<AccountSignupDialogComponent>,
    private dialog: MatDialog,
    private fb: FormBuilder,
    private userAccountService: UserAccountService
  ) {}

  loading = false;
  error = "";
  avatars: string[] = [
    "./assets/images/characters/Aphrodite.webp",
    "./assets/images/characters/Apollo.webp",
    "./assets/images/characters/Ares.webp",
    "./assets/images/characters/Artemis.webp",
    "./assets/images/characters/Athena.webp",
    "./assets/images/characters/Demeter.webp",
    "./assets/images/characters/Hephaestus.webp",
    "./assets/images/characters/Hera.webp",
    "./assets/images/characters/Hermes.webp",
    "./assets/images/characters/Hestia.webp",
    "./assets/images/characters/Poseidon.webp",
    "./assets/images/characters/Zeus.webp",
  ];
  form = this.fb.group({
    email: ["", [Validators.required, Validators.email]],
    password: [
      "",
      [
        Validators.required,
        Validators.minLength(8),
        Validators.maxLength(20),
        Validators.pattern(/^\S*$/),
      ],
    ],
    username: [
      "",
      [
        Validators.required,
        Validators.minLength(3),
        Validators.maxLength(20),
        Validators.pattern(/^\S*$/),
      ],
    ],
    avatarURL: [""],
  });

  goToSignIn() {
    this.dialogRef.close();
    this.dialog.open(AccountSigninDialogComponent, {
      panelClass: "custom-dialog",
    });
  }

  async onSubmit() {
    if (this.form.invalid) return;
    this.error = "";
    this.loading = true;

    const { email, password, username, avatarURL } = this.form.value;
    try {
      if (!(username || avatarURL)) {
        throw new Error("Pseudonyme et Avatar requis");
      } else if (!username) {
        throw new Error("Pseudonyme requis");
      } else if (!avatarURL) {
        throw new Error("Avatar requis");
      }
      console.log("userAccountService : signUp");
      await this.userAccountService
        .signUp(email!, password!, username!, avatarURL!)
        .then(() => {
          this.dialogRef.close(true);
          this.dialog.open(TemporaryDialogComponent, {
            data: {
              title: "Compte créé",
              message: "Compte créé avec succès",
              duration: 3000,
            },
          });
        })
        .catch((errorResponse: HttpErrorResponse) => {
          this.error = errorResponse.error;
        });
    } catch (err: any) {
      this.error = err?.message || "Erreur lors de la création du compte";
    } finally {
      this.loading = false;
    }
  }
}
