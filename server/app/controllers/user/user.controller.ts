import { User } from '@app/model/schema/user.schema';
import {UserService } from '@app/services/user/user.service';
import { Body, Controller, HttpStatus, Post, Res } from '@nestjs/common';
import { ApiCreatedResponse,ApiBadRequestResponse } from '@nestjs/swagger';
import { Response } from 'express';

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
  @Post("/")
  async createNewUserAccount(
    @Body() newUserAccount: Partial<User>,
    @Res() response: Response
  ) {
    try {
      const hasBeenCreated = await this.userService.createNewUserAccount(
        newUserAccount
      );
      if (hasBeenCreated !== null) {
        response.status(HttpStatus.CREATED).json(hasBeenCreated);
      }
    } catch (error) {
      response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
  }
}
