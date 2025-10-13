import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { HeaderComponent } from "@app/components/header/header.component";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";

interface StoreItem {
    id: string;
    title: string;
    price: number;
    imageUrl: string;
}

@Component({
    selector: "app-store-page",
    standalone: true,
    imports: [HeaderComponent, RouterLink],
    templateUrl: "./store-page.component.html",
    styleUrls: [
        "./store-page.component.scss",
        "../../../common/css/game-list-page.scss",
    ],
})
export class StorePageComponent implements OnInit {
    constructor(
        private socketService: SocketCommunicationService,
        private userAccountService: UserAccountService
    ) {}

    async ngOnInit() {
        if (!this.socketService.isSocketAlive?.()) {
            await this.socketService.connect();
        }
    }

    // TODO: TEMPORARY
    addFunds() {
        const currentBalance =
            this.userAccountService.accountDetails()?.balance ?? 0;
        const newBalance = currentBalance + 100;
        this.userAccountService.updateBalance(newBalance);
    }

    activeTab: "avatars" | "backgrounds" = "avatars";

    setActiveTab(tab: "avatars" | "backgrounds") {
        this.activeTab = tab;
    }

    avatarIcons: StoreItem[] = [
        {
            id: "avatar-1",
            title: "Avatar 1",
            price: 150,
            imageUrl: "assets/images/characters/Artemis.webp",
        },
        {
            id: "avatar-2",
            title: "Avatar 2",
            price: 200,
            imageUrl: "assets/images/characters/Apollo.webp",
        },
        {
            id: "avatar-3",
            title: "Avatar 3",
            price: 175,
            imageUrl: "assets/images/characters/Athena.webp",
        },
        {
            id: "avatar-4",
            title: "Avatar 4",
            price: 225,
            imageUrl: "assets/images/characters/Zeus.webp",
        },
        {
            id: "avatar-5",
            title: "Avatar 5",
            price: 250,
            imageUrl: "assets/images/characters/Hephaestus.webp",
        },
        {
            id: "avatar-6",
            title: "Avatar 6",
            price: 275,
            imageUrl: "assets/images/characters/Hera.webp",
        },
    ];

    backgroundPictures: StoreItem[] = [
        {
            id: "bg-1",
            title: "1",
            price: 300,
            imageUrl: "assets/images/backgrounds/title_page_bgd17.jpg",
        },
        {
            id: "bg-2",
            title: "2",
            price: 350,
            imageUrl: "assets/images/backgrounds/title_page_bgd19.jpg",
        },
        {
            id: "bg-3",
            title: "3",
            price: 325,
            imageUrl: "assets/images/backgrounds/title_page_bgd20.jpg",
        },
        {
            id: "bg-4",
            title: "4",
            price: 375,
            imageUrl: "assets/images/backgrounds/title_page_bgd21.jpg",
        },
    ];
}
