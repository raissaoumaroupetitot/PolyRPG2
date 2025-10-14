import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { HeaderComponent } from "@app/components/header/header.component";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import {
    BackgroundService,
    Background,
} from "@app/services/user-account/background/background.service";
import { CommonModule } from "@angular/common";

interface StoreItem {
    id: string;
    title: string;
    price: number;
    imageUrl: string;
    owned?: boolean;
}

@Component({
    selector: "app-store-page",
    standalone: true,
    imports: [HeaderComponent, RouterLink, CommonModule],
    templateUrl: "./store-page.component.html",
    styleUrls: [
        "./store-page.component.scss",
        "../../../common/css/game-list-page.scss",
    ],
})
export class StorePageComponent implements OnInit {
    activeTab: "avatars" | "backgrounds" = "avatars";
    isLoading = false;
    errorMessage = "";

    constructor(
        private socketService: SocketCommunicationService,
        private userAccountService: UserAccountService,
        public backgroundService: BackgroundService
    ) {}

    async ngOnInit() {
        if (!this.socketService.isSocketAlive?.()) {
            await this.socketService.connect();
        }

        console.log("Store ngOnInit - Loading data...");
        await this.loadBackgrounds();
        await this.loadBalance();
        console.log(
            "Available backgrounds:",
            this.backgroundService.availableBackgrounds()
        );
    }

    async loadBackgrounds() {
        try {
            this.isLoading = true;
            console.log("Fetching available backgrounds...");
            const backgrounds =
                await this.backgroundService.getAvailableBackgrounds();
            console.log("Received backgrounds:", backgrounds);
            console.log(
                "Signal value:",
                this.backgroundService.availableBackgrounds()
            );

            await this.backgroundService.getOwnedBackgrounds();
            console.log(
                "Owned backgrounds:",
                this.backgroundService.ownedBackgrounds()
            );
        } catch (error) {
            console.error("Error loading backgrounds:", error);
            this.errorMessage = "Impossible de charger les fonds d'écran";
        } finally {
            this.isLoading = false;
        }
    }

    async loadBalance() {
        try {
            await this.backgroundService.getBalance();
        } catch (error) {
            console.error("Error loading balance:", error);
        }
    }

    // TODO: TEMPORARY
    addFunds() {
        const currentBalance =
            this.userAccountService.accountDetails()?.balance ?? 0;
        const newBalance = currentBalance + 100;
        this.userAccountService.updateBalance(newBalance);
    }

    setActiveTab(tab: "avatars" | "backgrounds") {
        this.activeTab = tab;
    }

    async purchaseBackground(background: Background) {
        if (background.owned) {
            this.errorMessage = "Vous possédez déjà ce fond d'écran";
            return;
        }

        if (this.backgroundService.balance() < background.price) {
            this.errorMessage = "Solde insuffisant";
            return;
        }

        try {
            this.isLoading = true;
            this.errorMessage = "";

            const result = await this.backgroundService.purchaseBackground(
                background.url,
                background.price
            );

            // Update user account balance
            this.userAccountService.updateBalance(result.newBalance);

            // Reload backgrounds to update owned status
            await this.loadBackgrounds();
        } catch (error) {
            console.error("Error purchasing background:", error);
            this.errorMessage = "Échec de l'achat. Veuillez réessayer.";
        } finally {
            this.isLoading = false;
        }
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
}
