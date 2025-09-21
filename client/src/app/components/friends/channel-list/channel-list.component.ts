import { Component, EventEmitter, Output } from "@angular/core";
import { FormsModule } from "@angular/forms";
import {
    LucideAngularModule,
    Plus,
    Search,
    X,
    Check,
    LogOut,
    Trash2,
} from "lucide-angular";
import { MatDialog } from "@angular/material/dialog";
import { SimpleDialogComponent } from "@app/components/simple-dialog/simple-dialog.component";
import { ChannelSearchDialogComponent } from "../channel-search-dialog/channel-search-dialog.component";
import {
    Channel,
    SIDEBAR_CHANNELS,
} from "@app/temp-friends-and-channels-constants";

@Component({
    selector: "app-channel-list",
    standalone: true,
    imports: [LucideAngularModule, FormsModule],
    templateUrl: "./channel-list.component.html",
    styleUrl: "./channel-list.component.scss",
})
export class ChannelListComponent {
    @Output() channelSelected = new EventEmitter<Channel>();

    constructor(private dialog: MatDialog) {}
    readonly Plus = Plus;
    readonly Search = Search;
    readonly X = X;
    readonly Check = Check;
    readonly LogOut = LogOut;
    readonly Trash2 = Trash2;

    // TODO: Replace with real values
    channels = SIDEBAR_CHANNELS;

    selectedChannelId: number | null = null;
    creatingChannel = false;
    newChannelName = "";

    selectChannel(channel: Channel) {
        this.selectedChannelId = channel.id;
        this.channelSelected.emit(channel);
    }

    startCreating() {
        this.creatingChannel = true;
        this.newChannelName = "";
    }

    cancelCreating() {
        this.creatingChannel = false;
        this.newChannelName = "";
    }

    confirmCreating() {
        if (!this.newChannelName.trim()) return;
        const newChannel: Channel = {
            id: Date.now(),
            name: this.newChannelName.trim(),
            isRemovable: true,
        };
        this.channels.splice(1, 0, newChannel);
        this.cancelCreating();
    }

    deleteChannel(channelName: string, event: Event) {
        event.stopPropagation();
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Supprimer un canal",
                messages: [
                    "Voulez-vous supprimer le canal " + channelName + "?",
                ],
                options: ["Annuler", "Supprimer le canal"],
                confirm: true,
            },
        });
        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                // TODO: place delete channel logic here
                console.log("channel deleted");
            }
        });
    }

    leaveChannel(channelName: string, event: Event) {
        event.stopPropagation();
        const dialogRef = this.dialog.open(SimpleDialogComponent, {
            disableClose: true,
            data: {
                title: "Quitter un canal",
                messages: ["Voulez-vous quitter le canal " + channelName + "?"],
                options: ["Annuler", "Quitter le canal"],
                confirm: true,
            },
        });
        dialogRef.afterClosed().subscribe((result) => {
            if (result.action === "right") {
                // TODO: place leaving channel logic here
                console.log("channel quitted");
            }
        });
    }

    openChannelSearchDialog() {
        this.dialog.open(ChannelSearchDialogComponent, {
            disableClose: true,
            panelClass: "custom-dialog-container",
        });
    }
}
