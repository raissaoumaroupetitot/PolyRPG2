import { Prop, Schema, SchemaFactory } from "@nestjs/mongoose";
import { Document } from "mongoose";

@Schema()
export class User extends Document {
  @Prop({ type: String, required: true, index: true, unique: true })
  uid: string;

  @Prop({ type: String, required: true, unique: true })
  username: string;

  @Prop({ type: String, required: true })
  avatarUrl: string;

//   @Prop({ type: String, required: false })
//   friends: string[];

//   @Prop({ type: String, required: false })
//   blockedUsers: string[];
}

export const userSchema = SchemaFactory.createForClass(User);
