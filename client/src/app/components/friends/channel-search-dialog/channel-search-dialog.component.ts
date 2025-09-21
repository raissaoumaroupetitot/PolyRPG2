import { Component } from "@angular/core";
import { MatDialogRef } from "@angular/material/dialog";
import { LucideAngularModule, X, Search, Plus } from "lucide-angular";
import { Channel } from "../channel-list/channel-list.component";

@Component({
    selector: "app-channel-search-dialog",
    standalone: true,
    imports: [LucideAngularModule],
    templateUrl: "./channel-search-dialog.component.html",
    styleUrl: "./channel-search-dialog.component.scss",
})
export class ChannelSearchDialogComponent {
    readonly X = X;
    readonly Search = Search;
    readonly Plus = Plus;
    constructor(
        private dialogRef: MatDialogRef<ChannelSearchDialogComponent>
    ) {}

    allChannels: Channel[] = [
        { id: 6, name: "Canal 5", isRemovable: true },
        { id: 7, name: "Canal 6", isRemovable: true },
        { id: 8, name: "Canal 7", isRemovable: true },
        { id: 9, name: "Canal 8", isRemovable: true },
        { id: 10, name: "Canal 9", isRemovable: true },
        { id: 11, name: "Canal 10", isRemovable: true },
        { id: 12, name: "Canal 11", isRemovable: true },
        { id: 13, name: "Canal 12", isRemovable: true },
        { id: 14, name: "Canal 13", isRemovable: true },
        { id: 15, name: "Canal 14", isRemovable: true },
    ];

    closeDialog() {
        this.dialogRef.close();
    }
}
