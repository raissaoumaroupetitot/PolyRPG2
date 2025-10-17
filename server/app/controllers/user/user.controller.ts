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
    Logger,
} from "@nestjs/common";
import {
    ApiCreatedResponse,
    ApiBadRequestResponse,
    ApiOperation,
} from "@nestjs/swagger";
import * as admin from "firebase-admin";
import { UserAccount } from "@common/interfaces/user-account";
import { Response } from "express";
import { User } from "@app/model/schema/user.schema";
import { UserService } from "@app/services/user/user.service";

@Controller("user")
export class UserController {
    constructor(
        private userService: UserService,
        private logger: Logger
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
                throw new Error(
                    "Compte déjà connecté, veuillez vous déconnecter avant de vous reconnecter"
                );
            }
            const user = await this.userService.getUserAccount(
                decodedToken.uid
            );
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
            response
                .status(HttpStatus.INTERNAL_SERVER_ERROR)
                .send(error.message);
        }
    }

    @Get("/backgrounds/owned")
    @ApiOperation({ summary: "Get user's owned backgrounds" })
    async getOwnedBackgrounds(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get owned backgrounds started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get owned backgrounds Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const ownedBackgrounds = await this.userService.getOwnedBackgrounds(
                decodedToken.uid
            );

            response.status(HttpStatus.OK).json({
                ownedBackgrounds,
            });
            this.logger.log("Get owned backgrounds successfully completed");
        } catch (error) {
            this.logger.log("Get owned backgrounds error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Get("/backgrounds/selected")
    @ApiOperation({ summary: "Get user's selected background" })
    async getSelectedBackground(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get selected background started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get selected background Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const selectedBackground =
                await this.userService.getSelectedBackground(decodedToken.uid);

            response.status(HttpStatus.OK).json({
                selectedBackground,
            });
            this.logger.log("Get selected background successfully completed");
        } catch (error) {
            this.logger.log("Get selected background error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Post("/backgrounds/select")
    @ApiOperation({ summary: "Select a background from owned backgrounds" })
    async selectBackground(
        @Headers("Authorization") authHeader: string,
        @Body("backgroundURL") backgroundURL: string,
        @Res() response: Response
    ) {
        this.logger.log("Select background started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Select background Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            await this.userService.selectBackground(
                decodedToken.uid,
                backgroundURL
            );

            response.status(HttpStatus.OK).json({
                message: "Arrière-plan sélectionné avec succès",
                selectedBackground: backgroundURL,
            });
            this.logger.log("Select background successfully completed");
        } catch (error) {
            this.logger.log("Select background error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Post("/backgrounds/purchase")
    @ApiOperation({ summary: "Purchase a new background" })
    async purchaseBackground(
        @Headers("Authorization") authHeader: string,
        @Body("backgroundURL") backgroundURL: string,
        @Body("price") price: number,
        @Res() response: Response
    ) {
        this.logger.log("Purchase background started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Purchase background Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const result = await this.userService.purchaseBackground(
                decodedToken.uid,
                backgroundURL,
                price
            );

            response.status(HttpStatus.OK).json({
                message: "Arrière-plan acheté avec succès",
                newBalance: result.newBalance,
                ownedBackgrounds: result.ownedBackgrounds,
            });
            this.logger.log("Purchase background successfully completed");
        } catch (error) {
            this.logger.log("Purchase background error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Get("/backgrounds/available")
    @ApiOperation({ summary: "Get all available backgrounds for purchase" })
    async getAvailableBackgrounds(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get available backgrounds started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get available backgrounds Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const backgrounds = await this.userService.getAvailableBackgrounds(
                decodedToken.uid
            );

            response.status(HttpStatus.OK).json({
                availableBackgrounds: backgrounds,
            });
            this.logger.log("Get available backgrounds successfully completed");
        } catch (error) {
            this.logger.log("Get available backgrounds error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Get("/balance")
    @ApiOperation({ summary: "Get user's current balance" })
    async getBalance(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get balance started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get balance Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const balance = await this.userService.getBalance(decodedToken.uid);

            response.status(HttpStatus.OK).json({
                balance,
            });
            this.logger.log("Get balance successfully completed");
        } catch (error) {
            this.logger.log("Get balance error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    // Controller Endpoints for Avatar Purchase

    @Get("/avatars/owned")
    @ApiOperation({ summary: "Get user's owned purchasable avatars" })
    async getOwnedAvatars(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get owned avatars started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get owned avatars Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const ownedPurchasableAvatars =
                await this.userService.getOwnedAvatars(decodedToken.uid);

            response.status(HttpStatus.OK).json({
                ownedPurchasableAvatars,
            });
            this.logger.log("Get owned avatars successfully completed");
        } catch (error) {
            this.logger.log("Get owned avatars error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Post("/avatars/purchase")
    @ApiOperation({ summary: "Purchase a new avatar" })
    async purchaseAvatar(
        @Headers("Authorization") authHeader: string,
        @Body("avatarURL") avatarURL: string,
        @Body("price") price: number,
        @Res() response: Response
    ) {
        this.logger.log("Purchase avatar started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Purchase avatar Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const result = await this.userService.purchaseAvatar(
                decodedToken.uid,
                avatarURL,
                price
            );

            response.status(HttpStatus.OK).json({
                message: "Avatar acheté avec succès",
                newBalance: result.newBalance,
                ownedPurchasableAvatars: result.ownedPurchasableAvatars,
            });
            this.logger.log("Purchase avatar successfully completed");
        } catch (error) {
            this.logger.log("Purchase avatar error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Get("/avatars/available")
    @ApiOperation({ summary: "Get all available avatars for purchase" })
    async getAvailableAvatars(
        @Headers("Authorization") authHeader: string,
        @Res() response: Response
    ) {
        this.logger.log("Get available avatars started");
        if (!authHeader?.startsWith("Bearer ")) {
            this.logger.log("Get available avatars Auth error");
            return response
                .status(HttpStatus.UNAUTHORIZED)
                .send("Permission manquante");
        }

        const idToken = authHeader.split("Bearer ")[1];

        try {
            const decodedToken = await this.userService.verifyUser(idToken);
            const avatars = await this.userService.getAvailableAvatars(
                decodedToken.uid
            );

            response.status(HttpStatus.OK).json({
                availableAvatars: avatars,
            });
            this.logger.log("Get available avatars successfully completed");
        } catch (error) {
            this.logger.log("Get available avatars error");
            this.logger.log(error.message);
            response.status(HttpStatus.BAD_REQUEST).send(error.message);
        }
    }

    @Get("/themes/owned")
@ApiOperation({ summary: "Get user's owned themes" })
async getOwnedThemes(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
) {
    this.logger.log("Get owned themes started");
    if (!authHeader?.startsWith("Bearer ")) {
        this.logger.log("Get owned themes Auth error");
        return response
            .status(HttpStatus.UNAUTHORIZED)
            .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
        const decodedToken = await this.userService.verifyUser(idToken);
        const ownedThemes = await this.userService.getOwnedThemes(
            decodedToken.uid
        );

        response.status(HttpStatus.OK).json({
            ownedThemes,
        });
        this.logger.log("Get owned themes successfully completed");
    } catch (error) {
        this.logger.log("Get owned themes error");
        this.logger.log(error.message);
        response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
}

@Get("/themes/selected")
@ApiOperation({ summary: "Get user's selected theme" })
async getSelectedTheme(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
) {
    this.logger.log("Get selected theme started");
    if (!authHeader?.startsWith("Bearer ")) {
        this.logger.log("Get selected theme Auth error");
        return response
            .status(HttpStatus.UNAUTHORIZED)
            .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
        const decodedToken = await this.userService.verifyUser(idToken);
        const selectedTheme = await this.userService.getSelectedTheme(
            decodedToken.uid
        );

        response.status(HttpStatus.OK).json({
            selectedTheme,
        });
        this.logger.log("Get selected theme successfully completed");
    } catch (error) {
        this.logger.log("Get selected theme error");
        this.logger.log(error.message);
        response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
}

@Post("/themes/select")
@ApiOperation({ summary: "Select a theme from owned themes" })
async selectTheme(
    @Headers("Authorization") authHeader: string,
    @Body("theme") theme: string,
    @Res() response: Response
) {
    this.logger.log("Select theme started");
    if (!authHeader?.startsWith("Bearer ")) {
        this.logger.log("Select theme Auth error");
        return response
            .status(HttpStatus.UNAUTHORIZED)
            .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
        const decodedToken = await this.userService.verifyUser(idToken);
        await this.userService.selectTheme(decodedToken.uid, theme);

        response.status(HttpStatus.OK).json({
            message: "Thème sélectionné avec succès",
            selectedTheme: theme,
        });
        this.logger.log("Select theme successfully completed");
    } catch (error) {
        this.logger.log("Select theme error");
        this.logger.log(error.message);
        response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
}

@Post("/themes/purchase")
@ApiOperation({ summary: "Purchase a new theme" })
async purchaseTheme(
    @Headers("Authorization") authHeader: string,
    @Body("theme") theme: string,
    @Body("price") price: number,
    @Res() response: Response
) {
    this.logger.log("Purchase theme started");
    if (!authHeader?.startsWith("Bearer ")) {
        this.logger.log("Purchase theme Auth error");
        return response
            .status(HttpStatus.UNAUTHORIZED)
            .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
        const decodedToken = await this.userService.verifyUser(idToken);
        const result = await this.userService.purchaseTheme(
            decodedToken.uid,
            theme,
            price
        );

        response.status(HttpStatus.OK).json({
            message: "Thème acheté avec succès",
            newBalance: result.newBalance,
            ownedThemes: result.ownedThemes,
        });
        this.logger.log("Purchase theme successfully completed");
    } catch (error) {
        this.logger.log("Purchase theme error");
        this.logger.log(error.message);
        response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
}

@Get("/themes/available")
@ApiOperation({ summary: "Get all available themes for purchase" })
async getAvailableThemes(
    @Headers("Authorization") authHeader: string,
    @Res() response: Response
) {
    this.logger.log("Get available themes started");
    if (!authHeader?.startsWith("Bearer ")) {
        this.logger.log("Get available themes Auth error");
        return response
            .status(HttpStatus.UNAUTHORIZED)
            .send("Permission manquante");
    }

    const idToken = authHeader.split("Bearer ")[1];

    try {
        const decodedToken = await this.userService.verifyUser(idToken);
        const themes = await this.userService.getAvailableThemes(
            decodedToken.uid
        );

        response.status(HttpStatus.OK).json({
            availableThemes: themes,
        });
        this.logger.log("Get available themes successfully completed");
    } catch (error) {
        this.logger.log("Get available themes error");
        this.logger.log(error.message);
        response.status(HttpStatus.BAD_REQUEST).send(error.message);
    }
}
}
