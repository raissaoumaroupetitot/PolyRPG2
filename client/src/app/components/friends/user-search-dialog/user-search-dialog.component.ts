import { Component, EventEmitter, Input, Output } from "@angular/core";
import { UserListComponent } from "../user-list/user-list.component";
import { TempUser, UserListType } from "../friends-bar/friends-bar.component";
import { LucideAngularModule, Search } from "lucide-angular";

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
    users: TempUser[] = [
        {
            id: 4,
            username: "Haaland",
            profilePicture: "./assets/images/characters/Artemis.webp",
        },
        {
            id: 5,
            username: "Mbappe",
            profilePicture: "./assets/images/characters/Hera.webp",
        },
        {
            id: 6,
            username: "Lamine Yamal",
            profilePicture: "./assets/images/characters/Aphrodite.webp",
        },
        {
            id: 7,
            username: "Dembele",
            profilePicture: "./assets/images/characters/Zeus.webp",
        },
        {
            id: 8,
            username: "Raphinha",
            profilePicture: "./assets/images/characters/Poseidon.webp",
        },
        {
            id: 9,
            username: "Vinicius",
            profilePicture: "./assets/images/characters/Apollo.webp",
        },
        {
            id: 10,
            username: "Pedri",
            profilePicture: "./assets/images/characters/Hestia.webp",
        },
        {
            id: 11,
            username: "Ibrahimovic",
            profilePicture: "./assets/images/characters/Hephaestus.webp",
        },
        {
            id: 12,
            username: "Gyokeres",
            profilePicture: "./assets/images/characters/Demeter.webp",
        },
    ];

    onClose() {
        this.close.emit();
    }
}
