import {
  Body,
  Controller,
  Delete,
  Get,
  HttpStatus,
  Post,
  Res,
  Headers,
  Query,
  Param
} from "@nestjs/common";
import { ApiCreatedResponse, ApiBadRequestResponse, ApiOperation } from "@nestjs/swagger";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";
import { Response } from "express";
import { User } from "@app/model/schema/user.schema";
import { UserService } from "@app/services/user/user.service";

import { ApiProperty } from '@nestjs/swagger';
import { IsString, IsNotEmpty } from 'class-validator';

export class FriendRequestDto {
  @ApiProperty({
    description: 'UID of the user to send friend request to',
    example: 'abc123def456',
    type: String,
  })
  @IsString()
  @IsNotEmpty()
  receiverUid: string;
}

export class FriendRequestActionDto {
  @ApiProperty({
    description: 'UID of the user who sent the friend request',
    example: 'abc123def456',
    type: String,
  })
  @IsString()
  @IsNotEmpty()
  requesterUid: string;
}

@Controller("user")
export class UserController {
  constructor(private userService: UserService) {}

  @ApiCreatedResponse({
    description: "User account successfully created",
    type: User,
  })
  @ApiBadRequestResponse({
    description: "User account was not created",
  })
  @Post("/signup")
  async createNewUserAccount(
    @Body() newUserAccount: Partial<UserAccount>,
    @Res() response: Response
  ) {
    // console.log("Signup");
    // console.log(newUserAccount);
    try {
      const { user, token } = await this.userService.createNewUserAccount(
        newUserAccount
      );

      response.status(HttpStatus.CREATED).json({
        message: "Compte créé avec succèş",
        user,
        token,
      });
    } catch (error) {
    // console.log("Signup error");
    // console.log(error.message);
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @Get("/infos")
  async signIn(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    // console.log("signin");
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      if (this.userService.hasUserSignedIn(decodedToken.uid)) {
        throw new Error("Compte déjà connecté, veuillez vous déconnecter avant de vous reconnecter");
      }
      const user = await this.userService.getUserAccount(decodedToken.uid);
      this.userService.addActiveUser(decodedToken.uid);
      response.status(HttpStatus.OK).json({
        message: "Compte connecté",
        user,
      });
    } catch (error) {
      // console.log("Signin error");
      // console.log(error.message);
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @Post("/signout")
  async signOut(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);

      await this.userService.signUserOut(decodedToken.uid);
      this.userService.removeActiveUser(decodedToken.uid);
      response.status(HttpStatus.NO_CONTENT).send();
    } catch (error) {
      response.status(HttpStatus.UNAUTHORIZED).send("Sign-out failed");
    }
  }

  @Delete("/deleteAccount")
  async deleteUserAccount(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);

      const deleted = await this.userService.deleteUserAccount(
        decodedToken.uid
      );

      if (deleted) {
      this.userService.removeActiveUser(decodedToken.uid);
        response.status(HttpStatus.NO_CONTENT).send();
      } else {
        response.status(HttpStatus.NOT_FOUND).send("Compte non trouvé");
      }
    } catch (error) {
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }

  @Get("/all")
  async getAllUsers(@Res() response: Response) {
    try {
      const users = await this.userService.getAllUsers();
      response.status(HttpStatus.OK).json({
        message: "Users retrieved successfully",
        users,
      });
    } catch (error) {
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }

  @ApiOperation({ summary: "Send a friend request" })
  @Post("/friend-request/send")
  async sendFriendRequest(
    @Headers("Authorization") authHeader: string,
    @Body() friendRequestDto: FriendRequestDto,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      
      await this.userService.sendFriendRequest(
        decodedToken.uid,
        friendRequestDto.receiverUid
      );

      response.status(HttpStatus.CREATED).json({
        message: "Friend request sent successfully",
      });
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @ApiOperation({ summary: "Accept a friend request" })
  @Post("/friend-request/accept")
  async acceptFriendRequest(
    @Headers("Authorization") authHeader: string,
    @Body() friendRequestActionDto: FriendRequestActionDto,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      
      await this.userService.acceptFriendRequest(
        decodedToken.uid,
        friendRequestActionDto.requesterUid
      );

      response.status(HttpStatus.OK).json({
        message: "Friend request accepted successfully",
      });
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @ApiOperation({ summary: "Reject a friend request" })
  @Post("/friend-request/reject")
  async rejectFriendRequest(
    @Headers("Authorization") authHeader: string,
    @Body() friendRequestActionDto: FriendRequestActionDto,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      
      await this.userService.rejectFriendRequest(
        decodedToken.uid,
        friendRequestActionDto.requesterUid
      );

      response.status(HttpStatus.OK).json({
        message: "Friend request rejected successfully",
      });
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @ApiOperation({ summary: "Get all friend requests" })
  @Get("/friend-requests")
  async getFriendRequests(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      const friendRequests = await this.userService.getFriendRequests(decodedToken.uid);

      response.status(HttpStatus.OK).json({
        message: "Friend requests retrieved successfully",
        friendRequests,
      });
    } catch (error) {
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }

  @ApiOperation({ summary: "Get all friends" })
  @Get("/friends")
  async getFriends(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      const friends = await this.userService.getFriends(decodedToken.uid);

      response.status(HttpStatus.OK).json({
        message: "Friends retrieved successfully",
        friends,
      });
    } catch (error) {
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }

  @ApiOperation({ summary: "Remove a friend" })
  @Delete("/friends/:friendUid")
  async removeFriend(
    @Headers("Authorization") authHeader: string,
    @Param("friendUid") friendUid: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      
      await this.userService.removeFriend(decodedToken.uid, friendUid);

      response.status(HttpStatus.OK).json({
        message: "Friend removed successfully",
      });
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @ApiOperation({ summary: "Search users by username" })
  @Get("/search")
  async searchUsers(
    @Headers("Authorization") authHeader: string,
    @Query("username") username: string,
    @Res() response: Response
  ) {
    if (!authHeader?.startsWith("Bearer ")) {
      return response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Missing or invalid token");
    }

    if (!username || username.trim().length === 0) {
      return response
        .status(HttpStatus.BAD_REQUEST)
        .send("Username query is required");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);
      const users = await this.userService.searchUsersByUsername(
        username.trim(),
      );

      response.status(HttpStatus.OK).json({
        message: "Users found successfully",
        users,
      });
    } catch (error) {
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }
}
