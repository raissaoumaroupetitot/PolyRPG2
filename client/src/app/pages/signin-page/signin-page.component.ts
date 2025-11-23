import {CommonModule} from "@angular/common";
import {Component, effect} from "@angular/core";
import {FormBuilder, ReactiveFormsModule, Validators} from "@angular/forms";
import {MatButtonModule} from "@angular/material/button";
import {MatFormFieldModule} from "@angular/material/form-field";
import {MatInputModule} from "@angular/material/input";
import {MatSlideToggleModule} from "@angular/material/slide-toggle";
import {Router} from "@angular/router";
import {UserAccountService} from "@app/services/user-account/user-account/user-account.service";
import {PathRoute} from "@common/interfaces/route";
import {MatProgressSpinnerModule} from "@angular/material/progress-spinner";
import {FireAuthService} from "@app/services/user-account/fire-auth/fire-auth.service";
@Component({
  selector: "app-signin-page",
  standalone: true,
  imports: [
    CommonModule,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatInputModule,
    MatButtonModule,
    MatSlideToggleModule,
    MatProgressSpinnerModule,
  ],
  templateUrl: "./signin-page.component.html",
  styleUrl: "../../../common/css/signup-signin.scss",
})
export class SigninPageComponent {
  showPassword = false;

  constructor(
    private router: Router,
    private userAccountService: UserAccountService,
    private fb: FormBuilder,
    private authService: FireAuthService
  ) {
    effect(() => {
      if (this.userAccountService.isAuthenticated()) {
        this.router.navigate([PathRoute.Home]);
      }
    });
  }
  loading = false;
  error = "";
  form = this.fb.group({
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
  });

  goToSignUp() {
    this.router.navigate([PathRoute.SignUp]);
  }

  async onSubmit() {
    this.error = "";
    this.loading = true;
    const {username, password} = this.form.value;

    try {
      await this.userAccountService.signInWithUsernameAndPassword(
        username!,
        password!
      );
    } catch (errorResponse: any) {
      await this.authService.signOut();
      this.error = this.parseSignInError(errorResponse);
    } finally {
      this.loading = false;
    }
  }
  private parseSignInError(error: any): string {
    // Backend HTTP errors (from /infos endpoint)
    if (error?.error) {
      if (typeof error.error === "string") {
        return error.error;
      }
    }

    // Firebase authentication errors
    if (error?.code) {
      const firebaseErrors: Record<string, string> = {
        "wrong-password": "Mot de passe incorrect",
        "user-not-found": "Utilisateur introuvable",
        "too-many-requests": "Trop de tentatives. Réessayez plus tard",
        "network-request-failed": "Erreur réseau",
        "invalid-credential": "Mot de passe incorrect",
      };
      let errorMessage;
      Object.keys(firebaseErrors).forEach((key) => {
        if (error.code.includes(key)) {
          errorMessage = firebaseErrors[key];
          return;
        }
      });
      if (errorMessage) {
        return errorMessage;
      }
    }

    // Generic error message
    if (error?.message) {
      return error.message;
    }

    // Fallback
    return "Pseudonyme ou mot de passe invalide ou incorrect";
  }
}
