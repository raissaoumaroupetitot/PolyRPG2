import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import { environment } from "src/environments/environment";

@Injectable({
  providedIn: "root",
})
export class UserAccountService {
  readonly accountDetails: any = signal(null);
  private userURL: string = `${environment.serverUrl}/user`;

  constructor(
    private authService: FireAuthService,
    private http: HttpClient
  ) {
    effect(() => {
      const user = this.authService.currentUserSignal();
      if (user) {
        this.fetchAccountDetails();
      }
    });
  }

  async getAccountDetails() {
    return this.accountDetails;
  }

  async isUserConnected() {
    return this.authService.isUserConnected();
  }

  async fetchAccountDetails() {
    const token = await this.authService.getToken();
    await this.http
      .get(`${this.userURL}/infos`, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .subscribe({
        next: (response) => {
          console.log("signin successful!");
          console.log(response);
          const details = (response as any).user;
          this.accountDetails.set(details);
        },
      });
  }

  async signOut(): Promise<void> {
    const token = await this.authService.getToken();
    this.http
      .post(`${this.userURL}/signout`, null, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .subscribe({
        next: async (response) => {
          console.log("signout successful!");
          console.log(response);
          await this.authService.signOut();
          this.accountDetails.set(null);
        },
      });
  }
  async signInWithGoogle() {
    await this.authService.signInWithGoogle();
    await this.fetchAccountDetails();
  }

  async signIn(email: string, password: string): Promise<void> {
    await this.authService.signInWithEmailAndPassword(email, password);
    await this.fetchAccountDetails();
  }

  async signUp(
    email: string,
    password: string,
    username: string,
    avatarURL: string
  ) {
    return this.http
      .post(`${this.userURL}/signup`, {
        email,
        password,
        username,
        avatarURL,
      })
      .subscribe({
        next: (response) => {
          console.log("signup successful!");
          console.log(response);
          this.authService.signInWithCustomToken((response as any).token);
          const details = (response as any).user;
          this.accountDetails.set(details);
        },
        error: (error) => {
          throw new Error(
            `Érreur lors de la création du compte : ${error.message}`
          );
        },
      });
  }

  async deleteUserAccount() {
    const token = await this.authService.getToken();
    return this.http
      .delete(`${this.userURL}/deleteAccount`, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .subscribe({
        next: async (response) => {
          console.log("delete successful!");
          console.log(response);
          await this.authService.signOut();
          this.accountDetails.set(null);
        },
      });
  }
}
