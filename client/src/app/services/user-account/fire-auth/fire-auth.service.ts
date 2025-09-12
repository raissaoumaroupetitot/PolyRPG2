import { Injectable } from "@angular/core";
import {
  Auth,
  createUserWithEmailAndPassword,
  signInWithEmailAndPassword,
  signOut,
  onAuthStateChanged,
  User,
} from "@angular/fire/auth";

import {
  Firestore,
  doc,
  getDoc,
  runTransaction,
} from "@angular/fire/firestore";

@Injectable({ providedIn: "root" })
export class FireAuthService {
  currentUser: User | null = null;

  constructor(
    private auth: Auth,
    private firestore: Firestore
  ) {
    onAuthStateChanged(this.auth, (user) => (this.currentUser = user));
  }

  async isUsernameAvailable(username: string): Promise<boolean> {
    const docSnap = await getDoc(doc(this.firestore, "usernames", username));
    return !docSnap.exists();
  }

  async signUp(
    email: string,
    password: string,
    username: string,
    avatarURL: string
  ): Promise<any> {
    const usernameLower = username.toLowerCase();
    const available = await this.isUsernameAvailable(usernameLower);
    if (!available) throw new Error("Pseudonyme déjà utilisé");

    await runTransaction(this.firestore, async (transaction) => {
      const usernameRef = doc(this.firestore, "usernames", usernameLower);
      const usernameDoc = await transaction.get(usernameRef);
      if (usernameDoc.exists()) throw new Error("Pseudonyme déjà utilisé");
      const userCredential = await createUserWithEmailAndPassword(
        this.auth,
        email,
        password
      );
      transaction.set(usernameRef, { uid: userCredential.user.uid, email });
      return userCredential.user.uid;
    });
  }

  async signInWithEmailAndPassword(email: string, password: string) {
    return await signInWithEmailAndPassword(this.auth, email, password);
  }

  async signOut(): Promise<void> {
    await signOut(this.auth);
  }
}
