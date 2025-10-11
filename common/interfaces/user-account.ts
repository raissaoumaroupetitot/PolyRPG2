export interface UserAccount {
  uid: string;
  email?: string;
  password?: string;
  username?: string;
  avatarURL: string;
  friends?: string[];
  blockedUsers?: string[];
  createdAt?: Date;
}
