import { Component } from "@angular/core";
import { MatDialogRef } from "@angular/material/dialog";
import { LucideAngularModule, X, Search, Plus } from "lucide-angular";
import { ALL_CHANNELS } from "@app/temp-friends-and-channels-constants";
import { TranslateModule } from "@ngx-translate/core";

@Component({
    selector: "app-channel-search-dialog",
    standalone: true,
    imports: [LucideAngularModule, TranslateModule],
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

    // TODO: Replace with real values
    allChannels = ALL_CHANNELS;

    closeDialog() {
        this.dialogRef.close();
    }
}
