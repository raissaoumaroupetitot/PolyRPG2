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
}
