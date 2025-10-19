import { Component, OnInit } from "@angular/core";
import { MatDialogRef } from "@angular/material/dialog";
import { LucideAngularModule, X, Search, Plus } from "lucide-angular";
import { PrivateRoomService, PrivateRoom } from "@app/services/sockets/private-room/private-room.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { forkJoin } from "rxjs";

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
  private currentUserName: string | null = null;

  private joinedRoomIds = new Set<string>();

  constructor(
    private dialogRef: MatDialogRef<ChannelSearchDialogComponent>,
    private privateRoomService: PrivateRoomService,
    private userAccountService: UserAccountService
  ) {}

  ngOnInit() {
    const acc = this.userAccountService.accountDetails() as Account;
    if (acc) {
      this.currentUserId = acc.id ?? acc._id ?? acc.uid ?? null;
      this.currentUserName = acc.username ?? null;
    }

    if (this.currentUserId) {
      forkJoin([
        this.privateRoomService.getUserRooms(this.currentUserId),
        this.privateRoomService.getAllAvailableRooms(this.currentUserId)
      ]).subscribe({
        next: ([userRooms, availableRooms]: [PrivateRoom[], PrivateRoom[]]) => {
          this.joinedRoomIds = new Set(userRooms.map(r => r.roomId));

          const merged = [...userRooms, ...availableRooms];
          const uniqueRooms = merged.filter(
            (room, index, self) => index === self.findIndex((r) => r.roomId === room.roomId)
          );

          this.allChannels = uniqueRooms;
          this.filteredChannels = uniqueRooms;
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

  canJoin(channel: PrivateRoom): boolean {
    if (!this.currentUserId) return false;

    const isOwner = channel.ownerId === this.currentUserId;
    const alreadyJoined = this.joinedRoomIds.has(channel.roomId);

    return !isOwner && !alreadyJoined;
  }


  joinChannel(channel: PrivateRoom) {
    if (!this.currentUserId) return;
    const username = this.currentUserName ?? 'Unknown';

    this.privateRoomService.joinRoom(channel.roomId, this.currentUserId, username).subscribe({
      next: (joinedRoom: PrivateRoom) => {
        this.joinedRoomIds.add(channel.roomId);
        this.dialogRef.close(joinedRoom);
      },
      error: (err: unknown) => {
        console.error("Erreur en essayant de rejoindre le canal", err);
        this.dialogRef.close(null);
      },
    });
  }
}
