import { Prop, Schema, SchemaFactory } from "@nestjs/mongoose";
import { ApiProperty } from "@nestjs/swagger";

@Schema()
export class User {
  @ApiProperty({ type: String, required: false })
  uid: string;

  @ApiProperty({ type: String, required: true })
  username: string;

  @Prop({ type: String, required: true })
  avatarURL: string;

  @Prop({ type: String, required: true })
  email: string;

  @Prop({ type: String, required: true })
  password: string;

  @ApiProperty({ type: String, required: false })
  friends: string[];

  @ApiProperty({ type: String, required: false })
  friendsRequests: string[];

  @ApiProperty({ type: String, required: false })
  blockedUsers: string[];

  @ApiProperty({ type: Number, required: false })
  @Prop({ type: Number, default: 0 })
  balance: number;

  @ApiProperty({ type: String, required: false })
  @Prop({ type: String, default: ["./assets/images/backgrounds/title_page_bgd17.jpg"] })
  ownedBackgrounds: string[];

  @ApiProperty({ type: String, required: false })
  @Prop({ type: String, default: "./assets/images/backgrounds/title_page_bgd17.jpg" })
  selectedBackground: string;
}

export const userSchema = SchemaFactory.createForClass(User);
