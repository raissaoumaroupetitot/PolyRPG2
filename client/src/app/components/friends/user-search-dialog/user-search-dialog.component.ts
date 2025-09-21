import { Component, EventEmitter, Input, Output } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserListType } from "../friends-bar/friends-bar.component";
import { LucideAngularModule, Search } from "lucide-angular";
import { ALL_USERS, TempUser } from "@app/temp-friends-and-channels-constants";

@Component({
    selector: "app-user-search-dialog",
    standalone: true,
    imports: [UserListComponent, LucideAngularModule],
    templateUrl: "./user-search-dialog.component.html",
    styleUrl: "./user-search-dialog.component.scss",
})
export class UserSearchDialogComponent {
    @Input() userListType: UserListType;
    @Input() displayedUsers: TempUser[] = [];
    @Output() close = new EventEmitter<void>();

    readonly UserListType = UserListType;
    readonly Search = Search;

    // Temporary
    users = ALL_USERS

    onClose() {
        this.close.emit();
    }
}
