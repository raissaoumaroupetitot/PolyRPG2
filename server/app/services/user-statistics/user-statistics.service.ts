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
    
    if (!docSnapshot.exists) {
      await this.createUserStatistics(uid);
      const newDocSnapshot = await this.firebaseAdmin
        .firestore()
        .collection("statistics")
        .doc(uid)
        .get();
      return newDocSnapshot.data();
    }
    const data = docSnapshot.data();

    return data;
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
        await this.incrementStat(
          uid,
          isClassic ? "numOfClassicPartiesPlayed" : "numOfCTFPartiesPlayed"
        )
    );
  }

  private async incrementStat(
    uid: string,
    fieldToUpdate: string
  ) {
    try {
      const docRef = this.firebaseAdmin
        .firestore()
        .collection("statistics")
        .doc(uid);

      const docSnapshot = await docRef.get();

      if (!docSnapshot.exists) {
        await this.createUserStatistics(uid);
      }
      await docRef.update({
        [fieldToUpdate]: this.firebaseAdmin.firestore.FieldValue.increment(1),
      });
      console.log(`Incremented for UID: ${uid}`);
    } catch (error) {
      console.error(`Failed for UID ${uid}:`, error);
      throw error;
    }
  }

  async incrementChallengesCompleted(uid: string) {
    await this.incrementStat(uid, "challengesCompleted");
  }

  private async createUserStatistics(uid: string) {
    const initialStats = {
      numOfPartiesWon: 0,
      numOfClassicPartiesPlayed: 0,
      numOfCTFPartiesPlayed: 0,
      gameDurationsForPlayer: [],
      challengesCompleted: 0,
    };

    await this.firebaseAdmin
      .firestore()
      .collection("statistics")
      .doc(uid)
      .set(initialStats);

    console.log(`Created statistics for UID: ${uid}`);
  }
}
