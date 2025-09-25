import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import { environment } from "src/environments/environment";
import { UserAccount } from "../../../../../../common/interfaces/user-account"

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
          await this.authService.signOut();
          this.accountDetails.set(null);
        },
      });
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
          await this.authService.signOut();
          this.accountDetails.set(null);
        },
      });
  }

  async getAllUsers(): Promise<{ message: string; users: UserAccount[] } | undefined> {
    const token = await this.authService.getToken();
    return this.http
      .get<{ message: string; users: UserAccount[] }>(`${this.userURL}/all`, {
        headers: new HttpHeaders({ Authorization: `Bearer ${token}` }),
      })
      .toPromise();
  }

}
