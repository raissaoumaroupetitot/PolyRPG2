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
  Param,
  Logger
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
  constructor(private userService: UserService, private logger: Logger,
  ) {}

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
    this.logger.log("Signup started");
    this.logger.log(newUserAccount);
    try {
      const { user, token } = await this.userService.createNewUserAccount(
        newUserAccount
      );

      response.status(HttpStatus.CREATED).json({
        message: "Compte créé avec succèş",
        user,
        token,
      });
    this.logger.log("Signup succesfully completed");
    } catch (error) {
    this.logger.log("Signup error");
    this.logger.log(error.message);
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @Get("/infos")
  async signIn(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    this.logger.log("Signin started");
    if (!authHeader?.startsWith("Bearer ")) {
      this.logger.log("Signin Auth error");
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
      this.logger.log("Signin successfully completed");
    } catch (error) {
      this.logger.log("Signin error");
      this.logger.log(error.message);
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @Post("/signout")
  async signOut(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    this.logger.log("Signout started");
    if (!authHeader?.startsWith("Bearer ")) {
      this.logger.log("Signout Auth error");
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
      this.logger.log("Signout successfully completed");
    } catch (error) {
      this.logger.log("Signout error, sign out failed");
      response.status(HttpStatus.UNAUTHORIZED).send("Sign-out failed");
    }
  }

  @Delete("/deleteAccount")
  async deleteUserAccount(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
  ) {
    this.logger.log("Delete account started");
    if (!authHeader?.startsWith("Bearer ")) {
      this.logger.log("Delete account Auth error");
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
        this.logger.log("Delete account successfully completed");
      this.userService.removeActiveUser(decodedToken.uid);
        response.status(HttpStatus.NO_CONTENT).send();
      } else {
        this.logger.log("Delete account error, account not found");
        response.status(HttpStatus.NOT_FOUND).send("Compte non trouvé");
      }
    } catch (error) {
      this.logger.log("Delete account error");
      response.status(HttpStatus.INTERNAL_SERVER_ERROR).send(error.message);
    }
  }
}
