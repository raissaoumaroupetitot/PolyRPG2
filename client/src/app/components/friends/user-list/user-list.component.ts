import { Component, Input, OnInit } from "@angular/core";
import { UserListType } from "../friends-bar/friends-bar.component";
import {
    LucideAngularModule,
    UserRoundPlus,
    UserRoundMinus,
    Ban,
    Check,
    X,
} from "lucide-angular";
import { MatDialog } from "@angular/material/dialog";
import { SimpleDialogComponent } from "@app/components/simple-dialog/simple-dialog.component";
import { UserAccount } from "@common/interfaces/user-account";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";

@Component({
    selector: "app-user-list",
    standalone: true,
    imports: [LucideAngularModule],
    templateUrl: "./user-list.component.html",
    styleUrl: "./user-list.component.scss",
})
export class UserListComponent implements OnInit {
    @Input() users: UserAccount[] = [];
    @Input() userListType: UserListType;

    constructor(
        private dialog: MatDialog,
        private userAccountService: UserAccountService
    ) { }

    readonly UserRoundPlus = UserRoundPlus;
    readonly UserRoundMinus = UserRoundMinus;
    readonly Ban = Ban;
    readonly Check = Check;
    readonly X = X;

    ngOnInit() {
        this.userAccountService.initSocketListeners();
        this.userAccountService.loadInitialData();
    }

    unfriendPlayer(user: UserAccount) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Retirer un ami",
                messages: [
                    `Voulez-vous retirer ${user.username} de votre liste d'amis?`,
                ],
                options: ["Annuler", "Retirer l'ami"],
                confirm: true,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                this.userAccountService.removeFriend(user.uid);
                // console.log(`Friend removal request sent for ${user.username}`);
            }
        });
    }

    blockPlayer(isFriend: boolean, user: UserAccount) {
        const messages = isFriend
            ? [`Bloquer ${user.username}? Cette action le retirera aussi de vos amis.`]
            : [`Bloquer ${user.username}?`];

        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Bloquer un utilisateur",
                messages,
                options: ["Annuler", "Bloquer l'utilisateur"],
                confirm: true,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                this.userAccountService.blockUser(user.uid);
                console.log(`User ${user.username} blocked`);
            }
        });
    }

    // Ajoutez cette nouvelle méthode pour débloquer
    unblockPlayer(user: UserAccount) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Débloquer un utilisateur",
                messages: [`Voulez-vous débloquer ${user.username}?`],
                options: ["Annuler", "Débloquer"],
                confirm: true,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                this.userAccountService.unblockUser(user.uid);
                console.log(`User ${user.username} unblocked`);
            }
        });
    }

    // Ajoutez cette méthode pour vérifier si un utilisateur est un ami
    isUserFriend(user: UserAccount): boolean {
        return this.userAccountService.friends.some(friend => friend.uid === user.uid);
    }

    sendFriendRequest(user: UserAccount) {
        this.userAccountService.sendFriendRequest(user.uid);
    }

    acceptFriendRequest(user: UserAccount) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Demande d'amis acceptée",
                messages: [user.username + " est maintenant votre ami"],
                options: ["Fermer"],
                confirm: false,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            this.userAccountService.acceptFriendRequest(user.uid);
            console.log(`Friend request accepted for ${user.username}`);
        });
    }

    rejectFriendRequest(user: UserAccount) {
            const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Demande d'amis refusée",
                messages: ["Vous avez refusée la demande d'amis de " + user.username],
                options: ["Fermer"],
                confirm: false,
            },
        });

        dialogRef.afterClosed().subscribe((result) => {
            this.userAccountService.rejectFriendRequest(user.uid);
            console.log(`Friend request rejected for ${user.username}`);
        });
    }

    openFriendRequestDialog(user: UserAccount) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Demande envoyée",
                messages: [`Vous avez envoyé une demande d'amis à ${user.username}`],
                options: ["Fermer"],
                confirm: false,
            },
        });

        dialogRef.afterClosed().subscribe(async (result) => {
            await this.sendFriendRequest(user);
            // console.log("The dialog was closed");
        });
    }

    // private openFeedbackDialog(title: string, message: string) {
    //     const dialogRef = this.dialog.open(SimpleDialogComponent, {
    //         disableClose: true,
    //         data: {
    //             title: title,
    //             messages: [message],
    //             options: ["Fermer"],
    //             confirm: false,
    //         },
    //     });

    //     dialogRef.afterClosed().subscribe((result) => {
    //         console.log("The dialog was closed");
    //     });
    // }

    shouldShowAddFriendButton(user: UserAccount): boolean {
        return this.userListType === UserListType.SearchResults;
    }

    shouldShowAcceptRejectButtons(user: UserAccount): boolean {
        return this.userListType === UserListType.IncomingRequests;
    }

    shouldShowRemoveFriendButton(user: UserAccount): boolean {
        return this.userListType === UserListType.Friends;
    }

    isUserOnline(user: UserAccount): boolean {
        return this.userAccountService.isUserOnline(user.uid);
    }
}