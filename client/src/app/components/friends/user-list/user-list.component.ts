import { Component, Input } from "@angular/core";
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
import { UserAccount } from "../../../../../../common/interfaces/user-account"
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";

@Component({
    selector: "app-user-list",
    standalone: true,
    imports: [LucideAngularModule],
    templateUrl: "./user-list.component.html",
    styleUrl: "./user-list.component.scss",
})
export class UserListComponent {
    @Input() users: UserAccount[] = [];
    @Input() userListType: UserListType;

    constructor(private dialog: MatDialog, private userAccountService: UserAccountService) {}

    readonly UserRoundPlus = UserRoundPlus;
    readonly UserRoundMinus = UserRoundMinus;
    readonly Ban = Ban;
    readonly Check = Check;
    readonly X = X;

    unfriendPlayer(username?: string) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Retirer un ami",
                messages: [
                    "Voulez-vous retirer " +
                        username +
                        " de votre liste d'amis?",
                ],
                options: ["Annuler", "Retirer l'ami"],
                confirm: true,
            },
        });
        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                console.log("unfriended");
                // TODO: Implement actual unfriend logic
            }
        });
    }

    blockPlayer(isFriend: boolean, username?: string) {
        const messages = isFriend
            ? [
                  "Bloquer " +
                      username +
                      "? Cette action le retirera aussi de vos amis.",
              ]
            : ["Bloquer " + username + "?"];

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
                console.log("blocked");
                // TODO: Implement actual block logic
            }
        });
    }

    // Fixed method - now takes user UID as parameter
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
            // Send the friend request after showing the dialog
            await this.sendFriendRequest(user.uid);
            console.log("The dialog was closed");
        });
    }

    // Generic feedback dialog method
    openFeedbackDialog(title: string, message: string) {
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: title,
                messages: [message],
                options: ["Fermer"],
                confirm: false,
            },
        });
        
        dialogRef.afterClosed().subscribe((result) => {
            console.log("The dialog was closed");
        });
    }

    // Fixed sendFriendRequest method
    async sendFriendRequest(receiverUid: string) {
        try {
            const observable = await this.userAccountService.sendFriendRequest(receiverUid);
            observable.subscribe({
                next: (response) => {
                    console.log("Friend request sent successfully!", response);
                    // Optionally show success message or update UI
                },
                error: (error) => {
                    console.error("Failed to send friend request:", error);
                    // Show error dialog to user
                    this.openFeedbackDialog(
                        "Erreur", 
                        "Échec de l'envoi de la demande d'amis. Veuillez réessayer."
                    );
                }
            });
        } catch (err) {
            console.error("Failed to send friend request:", err);
            this.openFeedbackDialog(
                "Erreur", 
                "Une erreur s'est produite. Veuillez réessayer."
            );
        }
    }

    // Method to accept friend request
    async acceptFriendRequest(requesterUid: string, username: string | undefined) {
        try {
            const observable = await this.userAccountService.acceptFriendRequest(requesterUid);
            observable.subscribe({
                next: (response) => {
                    console.log("Friend request accepted successfully!", response);
                    this.openFeedbackDialog(
                        "Demande acceptée",
                        `${username} est maintenant votre ami`
                    );
                    // TODO: Update the UI to remove from requests and add to friends
                },
                error: (error) => {
                    console.error("Failed to accept friend request:", error);
                    this.openFeedbackDialog(
                        "Erreur", 
                        "Échec de l'acceptation de la demande. Veuillez réessayer."
                    );
                }
            });
        } catch (err) {
            console.error("Failed to accept friend request:", err);
        }
    }

    // Method to reject friend request
    async rejectFriendRequest(requesterUid: string, username: string | undefined) {
        try {
            const observable = await this.userAccountService.rejectFriendRequest(requesterUid);
            observable.subscribe({
                next: (response) => {
                    console.log("Friend request rejected successfully!", response);
                    this.openFeedbackDialog(
                        "Demande refusée",
                        `Vous avez refusé la demande de ${username}`
                    );
                    // TODO: Update the UI to remove from requests
                },
                error: (error) => {
                    console.error("Failed to reject friend request:", error);
                    this.openFeedbackDialog(
                        "Erreur", 
                        "Échec du refus de la demande. Veuillez réessayer."
                    );
                }
            });
        } catch (err) {
            console.error("Failed to reject friend request:", err);
        }
    }
}