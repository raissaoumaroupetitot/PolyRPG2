export interface UserAccount {
  uid: string;
  email?: string;
  password?: string;
  username?: string;
  avatarURL: string;
  friends?: string[];
  blocked?: string[];
  createdAt?: Date;
  createdAt?: Date;
}
