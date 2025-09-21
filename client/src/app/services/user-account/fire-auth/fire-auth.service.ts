import { Injectable, signal } from "@angular/core";
import {
  Auth,
  signInWithEmailAndPassword,
  signInWithCustomToken,
  signOut,
  onAuthStateChanged,
  User,
  getIdToken,
} from "@angular/fire/auth";

@Injectable({ providedIn: "root" })
export class FireAuthService {
  currentUserSignal = signal<User | null>(null);

  constructor(private auth: Auth) {
    onAuthStateChanged(this.auth, (user) => {
      this.currentUserSignal.set(user);
    });
  }

  async isUserConnected() {
    return this.currentUserSignal() !== null;
  }
  async getToken() {
    const user = this.currentUserSignal();
    if (user) {
      const token = await getIdToken(user, true);
      return token;
    }
    throw new Error("Utilisateur non authentifié");
  }

  async signInWithEmailAndPassword(email: string, password: string) {
    return await signInWithEmailAndPassword(this.auth, email, password);
  }

  async signInWithCustomToken(token: string) {
    return await signInWithCustomToken(this.auth, token);
  }

  async signOut(): Promise<void> {
    await signOut(this.auth);
  }
}
