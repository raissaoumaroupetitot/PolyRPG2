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
// import { TempUser } from "@app/temp-friends-and-channels-constants";
import { UserAccount } from "../../../../../../common/interfaces/user-account"

@Component({
    selector: "app-user-list",
    standalone: true,
    imports: [LucideAngularModule],
    templateUrl: "./user-list.component.html",
    styleUrl: "./user-list.component.scss",
})
export class UserListComponent {
    @Input() users: UserAccount[];
    @Input() userListType: UserListType;

    constructor(private dialog: MatDialog) {}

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
            }
        });
    }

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
}
