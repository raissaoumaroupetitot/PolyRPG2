import { Component, EventEmitter, Input, Output } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { UserListType } from "../friends-bar/friends-bar.component";
import { LucideAngularModule, Search } from "lucide-angular";
//import { TempUser } from "@app/temp-friends-and-channels-constants";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { UserAccount } from "../../../../../../common/interfaces/user-account"
@Component({
    selector: "app-user-search-dialog",
    standalone: true,
    imports: [UserListComponent, LucideAngularModule],
    templateUrl: "./user-search-dialog.component.html",
    styleUrl: "./user-search-dialog.component.scss",
})
export class UserSearchDialogComponent {
    @Input() userListType: UserListType;
    @Input() displayedUsers: UserAccount[] = [];
    @Output() close = new EventEmitter<void>();

    users: UserAccount[] = [];

    constructor(private userAccountService: UserAccountService) {

    }
    readonly UserListType = UserListType;
    readonly Search = Search;

    async ngOnInit() {
        try {
            const response = await this.userAccountService.getAllUsers();
            if (response) { // ensure it's not undefined
                this.users = response.users;
                console.log(this.users);
            }
        } catch (err) {
            console.error("Failed to fetch users:", err);
        }
    }


    onClose() {
        this.close.emit();
    }
}
