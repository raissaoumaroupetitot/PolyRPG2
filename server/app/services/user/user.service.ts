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
        createdAt: createdAt as any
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

  // async getAllUsers(): Promise<UserAccount[]> {
  //   try {
  //     const snapshot = await this.firebaseAdmin
  //       .firestore()
  //       .collection("users")
  //       .get();

  //     if (snapshot.empty) {
  //       return [];
  //     }

  //     return snapshot.docs.map((doc) => ({
  //       uid: doc.id,
  //       ...(doc.data() as UserAccount),
  //     }));
  //   } catch (error) {
  //     console.error("Error fetching users:", error);
  //     throw new Error("Failed to fetch users from Firestore");
  //   }
  // }

  async sendFriendRequest(senderUid: string, receiverUid: string): Promise<void> {
    if (senderUid === receiverUid) {
      throw new Error("Cannot send friend request to yourself");
    }

    const batch = this.firebaseAdmin.firestore().batch();

    const senderRef = this.firebaseAdmin.firestore().collection("users").doc(senderUid);
    const receiverRef = this.firebaseAdmin.firestore().collection("users").doc(receiverUid);

    const [senderDoc, receiverDoc] = await Promise.all([
      senderRef.get(),
      receiverRef.get()
    ]);

    if (!senderDoc.exists) {
      throw new Error("Sender not found");
    }
    if (!receiverDoc.exists) {
      throw new Error("Receiver not found");
    }

    const senderData = senderDoc.data();
    const receiverData = receiverDoc.data();

    if (senderData.friends?.includes(receiverUid)) {
      throw new Error("Users are already friends");
    }

    if (receiverData.blockedUsers?.includes(senderUid)) {
      throw new Error("Cannot send friend request to this user");
    }

    if (senderData.blockedUsers?.includes(receiverUid)) {
      throw new Error("Cannot send friend request to blocked user");
    }

    if (receiverData.friendRequests?.includes(senderUid)) {
      throw new Error("Friend request already sent");
    }

    if (senderData.friendRequests?.includes(receiverUid)) {
      throw new Error("This user has already sent you a friend request");
    }

    batch.update(receiverRef, {
      friendRequests: admin.firestore.FieldValue.arrayUnion(senderUid)
    });

    batch.update(senderRef, {
      sentFriendRequests: admin.firestore.FieldValue.arrayUnion(receiverUid)
    });

    await batch.commit();
  }

  async acceptFriendRequest(userUid: string, requesterUid: string): Promise<void> {
    const batch = this.firebaseAdmin.firestore().batch();

    const userRef = this.firebaseAdmin.firestore().collection("users").doc(userUid);
    const requesterRef = this.firebaseAdmin.firestore().collection("users").doc(requesterUid);

    const [userDoc, requesterDoc] = await Promise.all([
      userRef.get(),
      requesterRef.get()
    ]);

    if (!userDoc.exists || !requesterDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    const requesterData = requesterDoc.data();

    if (!userData.friendRequests?.includes(requesterUid)) {
      throw new Error("Friend request not found");
    }

    batch.update(userRef, {
      friends: admin.firestore.FieldValue.arrayUnion(requesterUid),
      friendRequests: admin.firestore.FieldValue.arrayRemove(requesterUid)
    });

    batch.update(requesterRef, {
      friends: admin.firestore.FieldValue.arrayUnion(userUid),
      sentFriendRequests: admin.firestore.FieldValue.arrayRemove(userUid)
    });

    await batch.commit();
  }

  async rejectFriendRequest(userUid: string, requesterUid: string): Promise<void> {
    const batch = this.firebaseAdmin.firestore().batch();

    const userRef = this.firebaseAdmin.firestore().collection("users").doc(userUid);
    const requesterRef = this.firebaseAdmin.firestore().collection("users").doc(requesterUid);

    const userDoc = await userRef.get();
    if (!userDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    if (!userData.friendRequests?.includes(requesterUid)) {
      throw new Error("Friend request not found");
    }

    batch.update(userRef, {
      friendRequests: admin.firestore.FieldValue.arrayRemove(requesterUid)
    });

    batch.update(requesterRef, {
      sentFriendRequests: admin.firestore.FieldValue.arrayRemove(userUid)
    });

    await batch.commit();
  }

  async getFriendRequests(uid: string): Promise<UserAccount[]> {
    const userDoc = await this.firebaseAdmin
      .firestore()
      .collection("users")
      .doc(uid)
      .get();

    if (!userDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    const friendRequestIds = userData.friendRequests || [];

    if (friendRequestIds.length === 0) {
      return [];
    }

    const friendRequestPromises = friendRequestIds.map(async (requesterId: string) => {
      const requesterDoc = await this.firebaseAdmin
        .firestore()
        .collection("users")
        .doc(requesterId)
        .get();

      if (requesterDoc.exists) {
        return {
          uid: requesterId,
          ...requesterDoc.data()
        } as UserAccount;
      }
      return null;
    });

    const friendRequests = await Promise.all(friendRequestPromises);
    return friendRequests.filter(request => request !== null);
  }

  async getFriends(uid: string): Promise<UserAccount[]> {
    const userDoc = await this.firebaseAdmin
      .firestore()
      .collection("users")
      .doc(uid)
      .get();

    if (!userDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    const friendIds = userData.friends || [];

    if (friendIds.length === 0) {
      return [];
    }

    const friendPromises = friendIds.map(async (friendId: string) => {
      const friendDoc = await this.firebaseAdmin
        .firestore()
        .collection("users")
        .doc(friendId)
        .get();

      if (friendDoc.exists) {
        return {
          uid: friendId,
          ...friendDoc.data()
        } as UserAccount;
      }
      return null;
    });

    const friends = await Promise.all(friendPromises);
    return friends.filter(friend => friend !== null);
  }

  async removeFriend(userUid: string, friendUid: string): Promise<void> {
    const batch = this.firebaseAdmin.firestore().batch();

    const userRef = this.firebaseAdmin.firestore().collection("users").doc(userUid);
    const friendRef = this.firebaseAdmin.firestore().collection("users").doc(friendUid);

    const [userDoc, friendDoc] = await Promise.all([
      userRef.get(),
      friendRef.get()
    ]);

    if (!userDoc.exists || !friendDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    if (!userData.friends?.includes(friendUid)) {
      throw new Error("Users are not friends");
    }

    batch.update(userRef, {
      friends: admin.firestore.FieldValue.arrayRemove(friendUid)
    });

    batch.update(friendRef, {
      friends: admin.firestore.FieldValue.arrayRemove(userUid)
    });

    await batch.commit();
  }

  async searchUsersByUsername(query: string): Promise<UserAccount[]> {
    try {
      const snapshot = await this.firebaseAdmin
        .firestore()
        .collection("users")
        .where("username", ">=", query.toLowerCase())
        .where("username", "<=", query.toLowerCase() + "\uf8ff")
        .get();

      if (snapshot.empty) {
        return [];
      }

      const users = snapshot.docs
        .map(doc => ({
          uid: doc.id,
          ...doc.data()
        } as UserAccount))

      return users;
    } catch (error) {
      console.error("Error searching users:", error);
      throw new Error("Failed to search users");
    }
  }

  // Ajoutez ces méthodes à votre UserService existant

  async blockUser(blockerUid: string, blockedUid: string): Promise<void> {
    if (blockerUid === blockedUid) {
      throw new Error("Cannot block yourself");
    }

    const batch = this.firebaseAdmin.firestore().batch();

    const blockerRef = this.firebaseAdmin.firestore().collection("users").doc(blockerUid);
    const blockedRef = this.firebaseAdmin.firestore().collection("users").doc(blockedUid);

    const [blockerDoc, blockedDoc] = await Promise.all([
      blockerRef.get(),
      blockedRef.get()
    ]);

    if (!blockerDoc.exists) {
      throw new Error("Blocker not found");
    }
    if (!blockedDoc.exists) {
      throw new Error("Blocked user not found");
    }

    const blockerData = blockerDoc.data();
    const blockedData = blockedDoc.data();

    // Vérifier si l'utilisateur est déjà bloqué
    if (blockerData.blockedUsers?.includes(blockedUid)) {
      throw new Error("User is already blocked");
    }

    // Ajouter à la liste des utilisateurs bloqués
    batch.update(blockerRef, {
      blockedUsers: admin.firestore.FieldValue.arrayUnion(blockedUid)
    });

    // Si ce sont des amis, les retirer mutuellement
    if (blockerData.friends?.includes(blockedUid)) {
      batch.update(blockerRef, {
        friends: admin.firestore.FieldValue.arrayRemove(blockedUid)
      });
      batch.update(blockedRef, {
        friends: admin.firestore.FieldValue.arrayRemove(blockerUid)
      });
    }

    // Retirer les demandes d'amis en attente (dans les deux sens)
    if (blockerData.friendRequests?.includes(blockedUid)) {
      batch.update(blockerRef, {
        friendRequests: admin.firestore.FieldValue.arrayRemove(blockedUid)
      });
      batch.update(blockedRef, {
        sentFriendRequests: admin.firestore.FieldValue.arrayRemove(blockerUid)
      });
    }

    if (blockerData.sentFriendRequests?.includes(blockedUid)) {
      batch.update(blockerRef, {
        sentFriendRequests: admin.firestore.FieldValue.arrayRemove(blockedUid)
      });
      batch.update(blockedRef, {
        friendRequests: admin.firestore.FieldValue.arrayRemove(blockerUid)
      });
    }

    await batch.commit();
  }

  async unblockUser(blockerUid: string, blockedUid: string): Promise<void> {
    const blockerRef = this.firebaseAdmin.firestore().collection("users").doc(blockerUid);
    const blockerDoc = await blockerRef.get();

    if (!blockerDoc.exists) {
      throw new Error("User not found");
    }

    const blockerData = blockerDoc.data();

    if (!blockerData.blockedUsers?.includes(blockedUid)) {
      throw new Error("User is not blocked");
    }

    await blockerRef.update({
      blockedUsers: admin.firestore.FieldValue.arrayRemove(blockedUid)
    });
  }

  async getBlockedUsers(uid: string): Promise<UserAccount[]> {
    const userDoc = await this.firebaseAdmin
      .firestore()
      .collection("users")
      .doc(uid)
      .get();

    if (!userDoc.exists) {
      throw new Error("User not found");
    }

    const userData = userDoc.data();
    const blockedUserIds = userData.blockedUsers || [];

    if (blockedUserIds.length === 0) {
      return [];
    }

    const blockedUserPromises = blockedUserIds.map(async (blockedId: string) => {
      const blockedDoc = await this.firebaseAdmin
        .firestore()
        .collection("users")
        .doc(blockedId)
        .get();

      if (blockedDoc.exists) {
        return {
          uid: blockedId,
          ...blockedDoc.data()
        } as UserAccount;
      }
      return null;
    });

    const blockedUsers = await Promise.all(blockedUserPromises);
    return blockedUsers.filter(user => user !== null);
  }

  async getAllUsers(requestingUid: string): Promise<UserAccount[]> {
    try {
      const snapshot = await this.firebaseAdmin
        .firestore()
        .collection("users")
        .get();

      if (snapshot.empty) {
        return [];
      }

      let users = snapshot.docs.map((doc) => ({
        uid: doc.id,
        ...(doc.data() as UserAccount),
      }));

      // If a uid is provided, filter blocked users bidirectionally
      if (requestingUid) {
        // Get users blocked by the requester
        const requestingUserDoc = await this.firebaseAdmin
          .firestore()
          .collection("users")
          .doc(requestingUid)
          .get();
        
        const requestingUserData = requestingUserDoc.data();
        const blockedByRequester = requestingUserData?.blockedUsers || [];

        users = users.filter(user => {
          // Exclude the requester themselves
          if (user.uid === requestingUid) {
            return false;
          }
          
          // Exclude users blocked BY the requester
          if (blockedByRequester.includes(user.uid)) {
            return false;
          }
          
          if (user.blockedUsers?.includes(requestingUid)) {
            return false;
          }
          
          return true;
        });
      }

      return users;
    } catch (error) {
      console.error("Error fetching users:", error);
      throw new Error("Failed to fetch users from Firestore");
    }
  }
}

