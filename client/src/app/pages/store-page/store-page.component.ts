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
            title: "Dionysus Avatar",
            price: 1,
            imageUrl: "assets/images/characters/Dionysus.webp",
        },
        {
            id: "avatar-2",
            title: "Hades Avatar",
            price: 2,
            imageUrl: "assets/images/characters/Hades.webp",
        },
        {
            id: "avatar-3",
            title: "Persephone Avatar",
            price: 3,
            imageUrl: "assets/images/characters/Persephone.webp",
        },
    ];

    backgroundPictures: StoreItem[] = [
        {
            id: "bg-1",
            title: "Persephone fond d'écran",
            price: 300,
            imageUrl: "assets/images/backgrounds/title_page_bgd22.jpg",
        },
        {
            id: "bg-2",
            title: "Guerrier Spartan",
            price: 350,
            imageUrl: "assets/images/backgrounds/title_page_bgd19.jpg",
        },
        {
            id: "bg-3",
            title: "Dionysus fond d'écran",
            price: 325,
            imageUrl: "assets/images/backgrounds/title_page_bgd20.jpg",
        },
        {
            id: "bg-4",
            title: "Hades fond d'écran",
            price: 375,
            imageUrl: "assets/images/backgrounds/title_page_bgd21.jpg",
        },
    ];
}
