import { Injectable, Inject } from "@nestjs/common";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";

@Injectable()
export class UserService {
  activeUsers: Set<string> = new Set();

  constructor(
    @Inject("FIREBASE_ADMIN") private readonly firebaseAdmin: typeof admin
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
    const usernameAlreadyExist = await this.firebaseAdmin
      .firestore()
      .collection("users")
      .where("username", "==", user.username)
      .limit(1)
      .get();

    if (!usernameAlreadyExist.empty) {
      throw new Error("Username already exist");
    }
    const firebaseUser = await this.firebaseAdmin.auth().createUser({
      email: user.email,
      password: user.password,
      displayName: user.username,
    });
    try {
      const userDocument: Partial<UserAccount> = {
        username: user.username,
        uid: firebaseUser.uid,
        email: firebaseUser.email,
        avatarURL: user.avatarURL,
      };

      await this.firebaseAdmin
        .firestore()
        .collection("users")
        .doc(firebaseUser.uid)
        .set(userDocument);
      const token = await this.firebaseAdmin
        .auth()
        .createCustomToken(firebaseUser.uid);

      return {
        user: {
          username: user.username,
          email: firebaseUser.email,
          avatarURL: user.avatarURL,
        },
        token,
      };
    } catch (error) {
      await this.firebaseAdmin.auth().deleteUser(firebaseUser.uid);
      throw new Error("User creation failed. Auth user reverted.");
    }
  }
}
