import { Injectable, Inject } from "@nestjs/common";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";
import { UserAccountValidator } from "@app/classes/user/user-account-validator/user-account-validator";
@Injectable()
export class UserService {
  activeUsers: Set<string> = new Set();

  constructor(
    @Inject("FIREBASE_ADMIN") private readonly firebaseAdmin: typeof admin,
  ) {}

  addActiveUser(uid:string){
    return this.activeUsers.add(uid);
  }

   removeActiveUser(uid:string){
    return this.activeUsers.delete(uid);
  }
  
  hasUserSignedIn(uid: string) {
    return this.activeUsers.has(uid);
  }

  async deleteUserAccount(uid: string): Promise<boolean> {
    let userData = null;
    try {
      const userDocRef = this.firebaseAdmin
        .firestore()
        .collection("users")
        .doc(uid);
      const userSnapshot = await userDocRef.get();
      userData = userSnapshot.exists ? userSnapshot.data() : null;

      await userDocRef.delete();

      await this.firebaseAdmin.auth().deleteUser(uid);
      return true;
    } catch (error) {
      if (userData) {
        await this.firebaseAdmin
          .firestore()
          .collection("users")
          .doc(uid)
          .set(userData);
      }

      return false;
    }
  }

  async signUserOut(uid: string) {
    await this.firebaseAdmin.auth().revokeRefreshTokens(uid);
  }
  async verifyUser(token: string) {
    return await this.firebaseAdmin.auth().verifyIdToken(token);
  }

  async getUserAccount(uid: string) {
    const docSnapshot = await this.firebaseAdmin
      .firestore()
      .collection("users")
      .doc(uid)
      .get();

    return docSnapshot.data();
  }

  async createNewUserAccount(user: Partial<UserAccount>) {
    const { username, email, password, avatarURL } = await UserAccountValidator.validateAccount(this.firebaseAdmin, user);
    const firebaseUser = await this.firebaseAdmin.auth().createUser({
      email,
      password,
      displayName: username,
    });

    try {
      const createdAt = this.firebaseAdmin.firestore.FieldValue.serverTimestamp();
      const userDocument: Partial<UserAccount> = {
        username,
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? email,
        avatarURL: avatarURL ?? null,
        createdAt
      };
      await this.firebaseAdmin.firestore().collection("users").doc(firebaseUser.uid).set(userDocument);
      const token = await this.firebaseAdmin.auth().createCustomToken(firebaseUser.uid);
      return {
        user: {
          username,
          email: firebaseUser.email ?? email,
          avatarURL: avatarURL ?? null,
        },
        token,
      };
    } catch (error) {
      await this.deleteAuthUser(firebaseUser.uid);
      console.error("createNewUserAccount failed, rolled back auth user", error);
      throw new Error("User creation failed. Auth user reverted.");
    }
  }

  private async deleteAuthUser(uid: string) {
    try {
      await this.firebaseAdmin.auth().deleteUser(uid);
    } catch (err) {
      console.error("Rollback: suppression de l'utilisateur Auth impossible", err);
    }
  }
}
