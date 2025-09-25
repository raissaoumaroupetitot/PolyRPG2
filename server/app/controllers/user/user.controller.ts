import {
  Body,
  Controller,
  Delete,
  Get,
  HttpStatus,
  Post,
  Res,
  Headers,
} from "@nestjs/common";
import { ApiCreatedResponse, ApiBadRequestResponse } from "@nestjs/swagger";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";
import { Response } from "express";
import { User } from "@app/model/schema/user.schema";
import { UserService } from "@app/services/user/user.service";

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
    try {
      const { user, token } = await this.userService.createNewUserAccount(
        newUserAccount
      );

      // 3. Return user info + token
      response.status(HttpStatus.CREATED).json({
        message: "User account successfully created",
        user,
        token,
      });
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }

  @Get("/infos")
  async signIn(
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
      const user = await this.userService.getUserAccount(decodedToken.uid);

      response.status(HttpStatus.OK).json({
        message: "User signed in",
        user,
      });
    } catch (error) {
      response
        .status(HttpStatus.UNAUTHORIZED)
        .send("Token verification failed");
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
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);

      await this.userService.signUserOut(decodedToken.uid);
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
        .send("Missing or invalid token");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
      const decodedToken = await this.userService.verifyUser(idToken);

      const deleted = await this.userService.deleteUserAccount(
        decodedToken.uid
      );

      if (deleted) {
        response.status(HttpStatus.NO_CONTENT).send();
      } else {
        response.status(HttpStatus.NOT_FOUND).send("User not found");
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
}
