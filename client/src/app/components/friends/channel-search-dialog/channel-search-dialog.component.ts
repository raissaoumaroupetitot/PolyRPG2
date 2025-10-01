import { Component, OnInit } from "@angular/core";
import { MatDialogRef } from "@angular/material/dialog";
import { LucideAngularModule, X, Search, Plus } from "lucide-angular";
import { PrivateRoomService, PrivateRoom } from "@app/services/sockets/private-room/private-room.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";

type Account = { id?: string; _id?: string; uid?: string; username?: string };

@Component({
  selector: "app-channel-search-dialog",
  standalone: true,
  imports: [LucideAngularModule],
  templateUrl: "./channel-search-dialog.component.html",
  styleUrl: "./channel-search-dialog.component.scss",
})
export class ChannelSearchDialogComponent implements OnInit {
  readonly X = X;
  readonly Search = Search;
  readonly Plus = Plus;

  allChannels: PrivateRoom[] = [];
  filteredChannels: PrivateRoom[] = [];
  searchTerm: string = "";

  private currentUserId: string | null = null;

  constructor(
    private dialogRef: MatDialogRef<ChannelSearchDialogComponent>,
    private privateRoomService: PrivateRoomService,
    private userAccountService: UserAccountService
  ) {}

  ngOnInit() {
    const acc = this.userAccountService.accountDetails() as Account | null;
    if (acc) {
      this.currentUserId = acc.id ?? acc._id ?? acc.uid ?? null;
    }

    if (this.currentUserId) {
      this.privateRoomService.getUserRooms(this.currentUserId).subscribe({
        next: (rooms: PrivateRoom[]) => {
          this.allChannels = rooms;
          this.filteredChannels = rooms;
        },
        error: (err: unknown) => console.error("Erreur chargement canaux", err),
      });
    }
  }

  closeDialog() {
    this.dialogRef.close();
  }

  onSearchChange(event: Event) {
    const value = (event.target as HTMLInputElement).value.toLowerCase();
    this.filteredChannels = this.allChannels.filter((c) =>
      c.name.toLowerCase().includes(value)
    );
  }
}
