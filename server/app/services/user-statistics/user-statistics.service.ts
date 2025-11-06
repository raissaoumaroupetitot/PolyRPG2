import { GameMode } from "@common/constants";
import { PlayerRecord } from "@common/interfaces/player";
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
        ...doc.data(),
      });
    });

    return allStatistics;
  }

  updatePlayersStatsAfterGame(
    playersRecords: Map<string, PlayerRecord>,
    winnerUserid: string,
    mode: string
  ) {
    this.incrementNumOfPartiesWon(winnerUserid);
    const userIds = Array.from(playersRecords.keys());
    this.incrementNumOfPartiesPlayed(userIds, mode === GameMode.Classic);
    playersRecords.forEach((playerRecord, uid) => {
      const gameDuration = this.calculatePlayerGameDuration(playerRecord);
      this.addGameDurationForPlayer(uid, gameDuration);
    });

  }

  private calculatePlayerGameDuration(playerRecord: PlayerRecord):number {
    const dropIns = playerRecord.dropIns;
    const dropOuts = playerRecord.dropOuts;
    const n = Math.min(dropIns.length, dropOuts.length);
    return Array.from(
      { length: n },
      (_, i) => dropOuts[i] - dropIns[i]
    ).reduce((acc, v) => acc + v, 0);
  }

  private async incrementNumOfPartiesWon(uid: string) {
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

  private async addGameDurationForPlayer(uid: string, gameDuration: number) {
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

  private async incrementNumOfPartiesPlayed(
    uids: string[],
    isClassic: boolean
  ) {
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

  private async createUserStatistics(uid: string) {
    const initialStats = {
      numOfPartiesWon: 0,
      numOfClassicPartiesPlayed: 0,
      numOfCTFPartiesPlayed: 0,
      gameDurationsForPlayer: [],
    };

    await this.firebaseAdmin
      .firestore()
      .collection("statistics")
      .doc(uid)
      .set(initialStats);

    console.log(`Created statistics for UID: ${uid}`);
  }
}
