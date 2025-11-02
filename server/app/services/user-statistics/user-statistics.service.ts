import { Injectable, Inject } from "@nestjs/common";
import * as admin from "firebase-admin";
@Injectable()
export class UserStatisticsService {
  activeUsers: Set<string> = new Set();

  constructor(
    @Inject("FIREBASE_ADMIN") private readonly firebaseAdmin: typeof admin
  ) {}
  async getUserStatistics(uid: string) {
    const docSnapshot = await this.firebaseAdmin
      .firestore()
      .collection("statistics")
      .doc(uid)
      .get();
    return docSnapshot.data();
  }

  async getAllUsersStatistics() {
    const snapshot = await this.firebaseAdmin
      .firestore()
      .collection("statistics")
      .get();
    
    const allStatistics = [];
    snapshot.forEach((doc) => {
      allStatistics.push({
        uid: doc.id,
        ...doc.data()
      });
    });
    
    return allStatistics;
  }

  async incrementNumOfPartiesWon(uid: string) {
    try {
      await this.firebaseAdmin
        .firestore()
        .collection("statistics")
        .doc(uid)
        .update({
          numOfPartiesWon: this.firebaseAdmin.firestore.FieldValue.increment(1),
        });
      console.log(`Incremented for UID: ${uid}`);
    } catch (error) {
      console.error(`Failed for UID ${uid}:`, error);
      throw error;
    }
  }
  async addGameDurationForPlayers(uids: string[], gameDuration: number) {
    uids.map(
      async (uid: string) =>
        await this.addGameDurationForPlayer(uid, gameDuration)
    );
  }

  async addGameDurationForPlayer(uid: string, gameDuration: number) {
    try {
      await this.firebaseAdmin
        .firestore()
        .collection("statistics")
        .doc(uid)
        .update({
          gameDurationsForPlayer:
            this.firebaseAdmin.firestore.FieldValue.arrayUnion(gameDuration),
        });
      console.log(`Incremented for UID: ${uid}`);
    } catch (error) {
      console.error(`Failed for UID ${uid}:`, error);
      throw error;
    }
  }

  async incrementNumOfPartiesPlayed(uids: string[], isClassic: boolean) {
    uids.map(
      async (uid: string) =>
        await this.incrementNumOfPartiesPlayedForPlayer(
          uid,
          isClassic ? "numOfClassicPartiesPlayed" : "numOfCTFPartiesPlayed"
        )
    );
  }

  private async incrementNumOfPartiesPlayedForPlayer(
    uid: string,
    fieldToUpdate: string
  ) {
    try {
      await this.firebaseAdmin
        .firestore()
        .collection("statistics")
        .doc(uid)
        .update({
          [fieldToUpdate]: this.firebaseAdmin.firestore.FieldValue.increment(1),
        });
      console.log(`Incremented for UID: ${uid}`);
    } catch (error) {
      console.error(`Failed for UID ${uid}:`, error);
      throw error;
    }
  }
}
