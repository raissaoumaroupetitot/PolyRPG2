import { HttpClient, HttpHeaders } from "@angular/common/http";
import { Injectable, signal, effect } from "@angular/core";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import { environment } from "src/environments/environment";
import { UserAccount } from "../../../../../../common/interfaces/user-account"
import { Observable } from "rxjs";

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

    /**
   * Send a friend request to another user
   */
  async sendFriendRequest(receiverUid: string): Promise<Observable<any>> {
    const token = await this.authService.getToken();
    return this.http.post(
      `${this.userURL}/friend-request/send`,
      { receiverUid },
      {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      }
    );
  }

  /**
   * Accept a friend request from another user
   */
  async acceptFriendRequest(requesterUid: string): Promise<Observable<any>> {
    const token = await this.authService.getToken();
    return this.http.post(
      `${this.userURL}/friend-request/accept`,
      { requesterUid },
      {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      }
    );
  }

  /**
   * Reject a friend request from another user
   */
  async rejectFriendRequest(requesterUid: string): Promise<Observable<any>> {
    const token = await this.authService.getToken();
    return this.http.post(
      `${this.userURL}/friend-request/reject`,
      { requesterUid },
      {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      }
    );
  }

  /**
   * Get all friend requests for the current user
   */
  async getFriendRequests(): Promise<{ message: string; friendRequests: any[] } | undefined> {
    const token = await this.authService.getToken();
    return this.http
      .get<{ message: string; friendRequests: any[] }>(`${this.userURL}/friend-requests`, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .toPromise();
  }

  /**
   * Get all friends for the current user
   */
  async getFriends(): Promise<{ message: string; friends: UserAccount[] } | undefined> {
    const token = await this.authService.getToken();
    return this.http
      .get<{ message: string; friends: UserAccount[] }>(`${this.userURL}/friends`, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .toPromise();
  }

  /**
   * Remove a friend
   */
  async removeFriend(friendUid: string): Promise<Observable<any>> {
    const token = await this.authService.getToken();
    return this.http.delete(`${this.userURL}/friends/${friendUid}`, {
      headers: new HttpHeaders({
        Authorization: `Bearer ${token}`,
      }),
    });
  }

  /**
   * Search users by username
   */
  async searchUsersByUsername(username: string): Promise<{ message: string; users: UserAccount[] } | undefined> {
    const token = await this.authService.getToken();
    return this.http
      .get<{ message: string; users: UserAccount[] }>(`${this.userURL}/search?username=${encodeURIComponent(username)}`, {
        headers: new HttpHeaders({
          Authorization: `Bearer ${token}`,
        }),
      })
      .toPromise();
  }

  // Helper methods for easier usage in components

  /**
   * Send friend request with subscription handling
   */
  sendFriendRequestWithCallback(
    receiverUid: string,
    onSuccess?: (response: any) => void,
    onError?: (error: any) => void
  ) {
    this.sendFriendRequest(receiverUid).then(observable => {
      observable.subscribe({
        next: (response) => {
          console.log("Friend request sent successfully!");
          if (onSuccess) onSuccess(response);
        },
        error: (error) => {
          console.error("Error sending friend request:", error);
          if (onError) onError(error);
        }
      });
    });
  }

  /**
   * Accept friend request with subscription handling
   */
  acceptFriendRequestWithCallback(
    requesterUid: string,
    onSuccess?: (response: any) => void,
    onError?: (error: any) => void
  ) {
    this.acceptFriendRequest(requesterUid).then(observable => {
      observable.subscribe({
        next: (response) => {
          console.log("Friend request accepted successfully!");
          if (onSuccess) onSuccess(response);
        },
        error: (error) => {
          console.error("Error accepting friend request:", error);
          if (onError) onError(error);
        }
      });
    });
  }

  /**
   * Reject friend request with subscription handling
   */
  rejectFriendRequestWithCallback(
    requesterUid: string,
    onSuccess?: (response: any) => void,
    onError?: (error: any) => void
  ) {
    this.rejectFriendRequest(requesterUid).then(observable => {
      observable.subscribe({
        next: (response) => {
          console.log("Friend request rejected successfully!");
          if (onSuccess) onSuccess(response);
        },
        error: (error) => {
          console.error("Error rejecting friend request:", error);
          if (onError) onError(error);
        }
      });
    });
  }

  /**
   * Remove friend with subscription handling
   */
  removeFriendWithCallback(
    friendUid: string,
    onSuccess?: (response: any) => void,
    onError?: (error: any) => void
  ) {
    this.removeFriend(friendUid).then(observable => {
      observable.subscribe({
        next: (response) => {
          console.log("Friend removed successfully!");
          if (onSuccess) onSuccess(response);
        },
        error: (error) => {
          console.error("Error removing friend:", error);
          if (onError) onError(error);
        }
      });
    });
  }
}

