import { Component } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { LucideAngularModule, Plus, Search, X, Check } from "lucide-angular";
import { MatDialog } from '@angular/material/dialog';
import { SimpleDialogComponent } from '@app/components/simple-dialog/simple-dialog.component';
import { ChannelSearchDialogComponent } from '../channel-search-dialog/channel-search-dialog.component';

export interface Channel {
  id: number;
  name: string;
  isRemovable?: boolean;
}

@Component({
  selector: 'app-channel-list',
  standalone: true,
  imports: [LucideAngularModule, FormsModule],
  templateUrl: './channel-list.component.html',
  styleUrl: './channel-list.component.scss'
})
export class ChannelListComponent {
  constructor(private dialog: MatDialog) {}
  readonly Plus = Plus;
  readonly Search = Search;
  readonly X = X;
  readonly Check = Check;

  channels: Channel[] = [
    { id: 1, name: "General", isRemovable: false },
    { id: 2, name: "Canal 1", isRemovable: true },
    { id: 3, name: "Canal 2", isRemovable: true },
    { id: 4, name: "Canal 3", isRemovable: true },
    { id: 5, name: "Canal 4", isRemovable: true },
  ];

  creatingChannel = false;
  newChannelName = "";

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
    this.channels.splice(1, 0, newChannel); // insert right after "General"
    this.cancelCreating();
  }

   deleteChannel(channelName: string) {
    const dialogRef = this.dialog.open(SimpleDialogComponent, {
     disableClose: true,
     data: {
      title: "Supprimer un canal",
      messages: ["Voulez-vous supprimer le canal " + channelName + "?"],
      options: ["Annuler", "Supprimer le canal"],
      confirm: true,
     },
    });
    dialogRef.afterClosed().subscribe((result) => {
     if (result.action === "right") {
      console.log("channel deleted");
     }
    });
   }

   openChannelSearchDialog() {
  this.dialog.open(ChannelSearchDialogComponent, {
    disableClose: true,
    panelClass: 'custom-dialog-container'
  });
}
}
