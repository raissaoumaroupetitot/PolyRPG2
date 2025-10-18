import { Injectable, Inject, Logger } from "@nestjs/common";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";
import { UserAccountValidator } from "@app/classes/user/user-account-validator/user-account-validator";
import { BACKGROUNDS_CATALOG, PURCHASABLE_AVATARS, THEMES_CATALOG } from "@app/constants";
import { Theme } from "@common/interfaces/theme";
@Injectable()
export class UserService {
    activeUsers: Set<string> = new Set();
    private readonly logger = new Logger(UserService.name);

    constructor(
        @Inject("FIREBASE_ADMIN") private readonly firebaseAdmin: typeof admin
    ) {}

    addActiveUser(uid: string) {
        return this.activeUsers.add(uid);
    }

    removeActiveUser(uid: string) {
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
        const { username, email, password, avatarURL } =
            await UserAccountValidator.validateAccount(
                this.firebaseAdmin,
                user
            );
        const firebaseUser = await this.firebaseAdmin.auth().createUser({
            email,
            password,
            displayName: username,
        });

        try {
            const createdAt =
                this.firebaseAdmin.firestore.FieldValue.serverTimestamp();
            const userDocument: Partial<UserAccount> = {
                username,
                uid: firebaseUser.uid,
                email: firebaseUser.email ?? email,
                avatarURL: avatarURL ?? null,
                createdAt: createdAt as any,
                balance: 0,
                ownedBackgrounds: [
                    "./assets/images/backgrounds/title_page_bgd16.jpg",
                ],
                selectedBackground:
                    "./assets/images/backgrounds/title_page_bgd16.jpg",
                ownedThemes: [Theme.Gold, Theme.Blue],
                selectedTheme: Theme.Gold,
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
                    username,
                    email: firebaseUser.email ?? email,
                    avatarURL: avatarURL ?? null,
                },
                token,
            };
        } catch (error) {
            await this.deleteAuthUser(firebaseUser.uid);
            console.error(
                "createNewUserAccount failed, rolled back auth user",
                error
            );
            throw new Error("User creation failed. Auth user reverted.");
        }
    }

    private async deleteAuthUser(uid: string) {
        try {
            await this.firebaseAdmin.auth().deleteUser(uid);
        } catch (err) {
            console.error(
                "Rollback: suppression de l'utilisateur Auth impossible",
                err
            );
        }
    }

    async getAllUsers(): Promise<UserAccount[]> {
        try {
            const snapshot = await this.firebaseAdmin
                .firestore()
                .collection("users")
                .get();

            if (snapshot.empty) {
                return [];
            }

            return snapshot.docs.map((doc) => ({
                uid: doc.id,
                ...(doc.data() as UserAccount),
            }));
        } catch (error) {
            console.error("Error fetching users:", error);
            throw new Error("Failed to fetch users from Firestore");
        }
    }

    async sendFriendRequest(
        senderUid: string,
        receiverUid: string
    ): Promise<void> {
        if (senderUid === receiverUid) {
            throw new Error("Cannot send friend request to yourself");
        }

        const batch = this.firebaseAdmin.firestore().batch();

        const senderRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(senderUid);
        const receiverRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(receiverUid);

        const [senderDoc, receiverDoc] = await Promise.all([
            senderRef.get(),
            receiverRef.get(),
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
            friendRequests: admin.firestore.FieldValue.arrayUnion(senderUid),
        });

        batch.update(senderRef, {
            sentFriendRequests:
                admin.firestore.FieldValue.arrayUnion(receiverUid),
        });

        await batch.commit();
    }

    async acceptFriendRequest(
        userUid: string,
        requesterUid: string
    ): Promise<void> {
        const batch = this.firebaseAdmin.firestore().batch();

        const userRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(userUid);
        const requesterRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(requesterUid);

        const [userDoc, requesterDoc] = await Promise.all([
            userRef.get(),
            requesterRef.get(),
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
            friendRequests:
                admin.firestore.FieldValue.arrayRemove(requesterUid),
        });

        batch.update(requesterRef, {
            friends: admin.firestore.FieldValue.arrayUnion(userUid),
            sentFriendRequests: admin.firestore.FieldValue.arrayRemove(userUid),
        });

        await batch.commit();
    }

    async rejectFriendRequest(
        userUid: string,
        requesterUid: string
    ): Promise<void> {
        const batch = this.firebaseAdmin.firestore().batch();

        const userRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(userUid);
        const requesterRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(requesterUid);

        const userDoc = await userRef.get();
        if (!userDoc.exists) {
            throw new Error("User not found");
        }

        const userData = userDoc.data();
        if (!userData.friendRequests?.includes(requesterUid)) {
            throw new Error("Friend request not found");
        }

        batch.update(userRef, {
            friendRequests:
                admin.firestore.FieldValue.arrayRemove(requesterUid),
        });

        batch.update(requesterRef, {
            sentFriendRequests: admin.firestore.FieldValue.arrayRemove(userUid),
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

        const friendRequestPromises = friendRequestIds.map(
            async (requesterId: string) => {
                const requesterDoc = await this.firebaseAdmin
                    .firestore()
                    .collection("users")
                    .doc(requesterId)
                    .get();

                if (requesterDoc.exists) {
                    return {
                        uid: requesterId,
                        ...requesterDoc.data(),
                    } as UserAccount;
                }
                return null;
            }
        );

        const friendRequests = await Promise.all(friendRequestPromises);
        return friendRequests.filter((request) => request !== null);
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
                    ...friendDoc.data(),
                } as UserAccount;
            }
            return null;
        });

        const friends = await Promise.all(friendPromises);
        return friends.filter((friend) => friend !== null);
    }

    async removeFriend(userUid: string, friendUid: string): Promise<void> {
        const batch = this.firebaseAdmin.firestore().batch();

        const userRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(userUid);
        const friendRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(friendUid);

        const [userDoc, friendDoc] = await Promise.all([
            userRef.get(),
            friendRef.get(),
        ]);

        if (!userDoc.exists || !friendDoc.exists) {
            throw new Error("User not found");
        }

        const userData = userDoc.data();
        if (!userData.friends?.includes(friendUid)) {
            throw new Error("Users are not friends");
        }

        batch.update(userRef, {
            friends: admin.firestore.FieldValue.arrayRemove(friendUid),
        });

        batch.update(friendRef, {
            friends: admin.firestore.FieldValue.arrayRemove(userUid),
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

            const users = snapshot.docs.map(
                (doc) =>
                    ({
                        uid: doc.id,
                        ...doc.data(),
                    }) as UserAccount
            );

            return users;
        } catch (error) {
            console.error("Error searching users:", error);
            throw new Error("Failed to search users");
        }
    }

    async updateUserBalance(uid: string, amount: number): Promise<number> {
        const userRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid);

        const userDoc = await userRef.get();
        if (!userDoc.exists) {
            throw new Error("User not found");
        }

        await userRef.update({
            balance: amount,
        });

        this.logger.log(`User balance updated to ${amount}`);

        return amount;
    }



    async getOwnedBackgrounds(uid: string): Promise<string[]> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return userData?.ownedBackgrounds || [];
    }

    async getSelectedBackground(uid: string): Promise<string> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return (
            userData?.selectedBackground ||
            "./assets/images/backgrounds/title_page_bgd17.jpg"
        );
    }

    async selectBackground(uid: string, backgroundURL: string): Promise<void> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        const ownedBackgrounds = userData?.ownedBackgrounds || [];

        if (!ownedBackgrounds.includes(backgroundURL)) {
            throw new Error("Vous ne possédez pas cet arrière-plan");
        }

        await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .update({
                selectedBackground: backgroundURL,
            });
    }

    async purchaseBackground(
        uid: string,
        backgroundURL: string,
        price: number
    ): Promise<{ newBalance: number; ownedBackgrounds: string[] }> {
        const userDocRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid);

        // Use a transaction to ensure atomic balance update
        const result = await this.firebaseAdmin
            .firestore()
            .runTransaction(async (transaction) => {
                const userDoc = await transaction.get(userDocRef);

                if (!userDoc.exists) {
                    throw new Error("Utilisateur non trouvé");
                }

                const userData = userDoc.data();
                const currentBalance = userData?.balance || 0;
                const ownedBackgrounds = userData?.ownedBackgrounds || [];

                // Check if already owned
                if (ownedBackgrounds.includes(backgroundURL)) {
                    throw new Error("Vous possédez déjà cet arrière-plan");
                }

                // Check if sufficient balance
                if (currentBalance < price) {
                    throw new Error("Solde insuffisant");
                }

                const newBalance = currentBalance - price;
                const updatedOwnedBackgrounds = [
                    ...ownedBackgrounds,
                    backgroundURL,
                ];

                transaction.update(userDocRef, {
                    balance: newBalance,
                    ownedBackgrounds: updatedOwnedBackgrounds,
                });

                return {
                    newBalance,
                    ownedBackgrounds: updatedOwnedBackgrounds,
                };
            });

        return result;
    }

    async getAvailableBackgrounds(
        uid: string
    ): Promise<
        Array<{ url: string; price: number; title: string; owned: boolean }>
    > {
        const backgroundCatalog = BACKGROUNDS_CATALOG;

        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        const ownedBackgrounds = userData?.ownedBackgrounds || [];

        return backgroundCatalog.map((bg) => ({
            ...bg,
            owned: ownedBackgrounds.includes(bg.url),
        }));
    }

    // Service Methods for Avatar Purchase

    async getOwnedAvatars(uid: string): Promise<string[]> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return userData?.ownedPurchasableAvatars || [];
    }

    async purchaseAvatar(
        uid: string,
        avatarURL: string,
        price: number
    ): Promise<{ newBalance: number; ownedPurchasableAvatars: string[] }> {
        const userDocRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid);

        // Use a transaction to ensure atomic balance update
        const result = await this.firebaseAdmin
            .firestore()
            .runTransaction(async (transaction) => {
                const userDoc = await transaction.get(userDocRef);

                if (!userDoc.exists) {
                    throw new Error("Utilisateur non trouvé");
                }

                const userData = userDoc.data();
                const currentBalance = userData?.balance || 0;
                const ownedPurchasableAvatars =
                    userData?.ownedPurchasableAvatars || [];

                // Check if already owned
                if (ownedPurchasableAvatars.includes(avatarURL)) {
                    throw new Error("Vous possédez déjà cet avatar");
                }

                // Check if sufficient balance
                if (currentBalance < price) {
                    throw new Error("Solde insuffisant");
                }

                const newBalance = currentBalance - price;
                const updatedOwnedAvatars = [
                    ...ownedPurchasableAvatars,
                    avatarURL,
                ];

                transaction.update(userDocRef, {
                    balance: newBalance,
                    ownedPurchasableAvatars: updatedOwnedAvatars,
                });

                return {
                    newBalance,
                    ownedPurchasableAvatars: updatedOwnedAvatars,
                };
            });

        return result;
    }

    async getAvailableAvatars(
        uid: string
    ): Promise<
        Array<{ src: string; price: number; title: string; owned: boolean }>
    > {
        const avatarCatalog = PURCHASABLE_AVATARS;

        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        const ownedPurchasableAvatars = userData?.ownedPurchasableAvatars || [];

        return avatarCatalog.map((avatar) => ({
            ...avatar,
            owned: ownedPurchasableAvatars.includes(avatar.src),
        }));
    }

    async getBalance(uid: string): Promise<number> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return userData?.balance || 0;
    }

    async adjustBalance(uid: string, amount: number): Promise<number> {
        const userRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid);

        const userDoc = await userRef.get();
        if (!userDoc.exists) {
            throw new Error("User not found");
        }

        const userData = userDoc.data();
        const currentBalance = userData?.balance || 0;
        const newBalance = currentBalance + amount;

        await userRef.update({
            balance: newBalance,
        });

        this.logger.log(`User balance adjusted by ${amount}. New balance: ${newBalance}`);

        return newBalance;
    }

    async getSelectedTheme(uid: string): Promise<string> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return userData?.selectedTheme || Theme.Gold;
    }

    async selectTheme(uid: string, theme: string): Promise<void> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        const ownedThemes = userData?.ownedThemes || [Theme.Gold];

        if (!ownedThemes.includes(theme)) {
            throw new Error("Vous ne possédez pas ce thème");
        }

        await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .update({
                selectedTheme: theme,
            });
    }

    async purchaseTheme(
        uid: string,
        theme: string,
        price: number
    ): Promise<{ newBalance: number; ownedThemes: string[] }> {
        const userDocRef = this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid);

        // Use a transaction to ensure atomic balance update
        const result = await this.firebaseAdmin
            .firestore()
            .runTransaction(async (transaction) => {
                const userDoc = await transaction.get(userDocRef);

                if (!userDoc.exists) {
                    throw new Error("Utilisateur non trouvé");
                }

                const userData = userDoc.data();
                const currentBalance = userData?.balance || 0;
                const ownedThemes = userData?.ownedThemes || [Theme.Gold];

                // Check if already owned
                if (ownedThemes.includes(theme)) {
                    throw new Error("Vous possédez déjà ce thème");
                }

                // Check if sufficient balance
                if (currentBalance < price) {
                    throw new Error("Solde insuffisant");
                }

                const newBalance = currentBalance - price;
                const updatedOwnedThemes = [...ownedThemes, theme];

                transaction.update(userDocRef, {
                    balance: newBalance,
                    ownedThemes: updatedOwnedThemes,
                });

                return {
                    newBalance,
                    ownedThemes: updatedOwnedThemes,
                };
            });

        return result;
    }

    async getAvailableThemes(
        uid: string
    ): Promise<Array<{ id: number; value: string; price: number; label: string; owned: boolean; colorClass: string }>> {
        const themeCatalog = THEMES_CATALOG;

        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        const ownedThemes = userData?.ownedThemes || [Theme.Gold];

        return themeCatalog.map((t) => ({
            ...t,
            owned: ownedThemes.includes(t.value),
        }));
    }

    async getOwnedThemes(uid: string): Promise<string[]> {
        const userDoc = await this.firebaseAdmin
            .firestore()
            .collection("users")
            .doc(uid)
            .get();

        if (!userDoc.exists) {
            throw new Error("Utilisateur non trouvé");
        }

        const userData = userDoc.data();
        return userData?.ownedThemes || [Theme.Gold];
    }

    // TODO: PLS, I NEED TO REFACTOR, THIS IS DIGUSTING
}
