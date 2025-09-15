import { Injectable } from "@nestjs/common";
import { Socket } from "socket.io";
import { InjectModel } from "@nestjs/mongoose";
import { User } from "@app/model/schema/user.schema";
import { Model } from "mongoose";

@Injectable()
export class UserService {
  private activeUsers: Map<String, Socket> = new Map();
  constructor(@InjectModel(User.name) private userModel: Model<User>) {}

  async signUserIn(socket: Socket, uid: String, callback: any) {
    const maybeUserModel = await this.userModel.findOne({ uid });
    this.activeUsers.set(uid, socket);
    callback(maybeUserModel);
  }

  async signUserOut(uid: String) {
    this.activeUsers.delete(uid);
  }

  async createNewUserAccount(user: Partial<User>): Promise<User | null> {
    const maybeUserModel = await this.userModel.create(user);
    return maybeUserModel;
  }
}
