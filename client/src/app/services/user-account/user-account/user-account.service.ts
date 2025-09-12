import { HttpClient } from "@angular/common/http";
import { Injectable } from "@angular/core";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { FireAuthService } from "@app/services/user-account/fire-auth/fire-auth.service";
import {
  ClientToServerEvent,
  ServerToClientEvent,
} from "@common/socket.events";
import { environment } from "src/environments/environment";

@Injectable({
  providedIn: "root",
})
export class UserAccountService {
  private accountDetails: any = null;
  private apiURL = `${environment.serverUrl}/accounts`;

  constructor(
    private authService: FireAuthService,
    private http: HttpClient,
    private socketCommunicationService: SocketCommunicationService
  ) {
    this.socketCommunicationService.on(
      ServerToClientEvent.UserSignedIn,
      (accountDetails: {
        uid: string;
        username: string;
        avatarURL: string;
      }) => {
        this.accountDetails = accountDetails;
      }
    );
  }

  async getAccountDetails() {
    return this.accountDetails;
  }

  async signOut(): Promise<void> {
    this.socketCommunicationService.send(
      ClientToServerEvent.SignOut,
      this.accountDetails.uid
    );
    await this.authService.signOut();
    this.accountDetails = null;
  }

  async signIn(email: string, password: string) {
    const userCredential = await this.authService.signInWithEmailAndPassword(
      email,
      password
    );
    this.socketCommunicationService.send(
      ClientToServerEvent.SignIn,
      userCredential.user.uid
    );
  }

  async signUp(
    email: string,
    password: string,
    username: string,
    avatarURL: string
  ) {
    this.authService
      .signUp(email, password, username, avatarURL)
      .then((uid: string) => {
        this.http.put(this.apiURL, {
          uid,
          username,
          avatarURL,
        });
        this.accountDetails = { uid, username, avatarURL };
      })
      .catch((error) => console.error(error));
  }
}
