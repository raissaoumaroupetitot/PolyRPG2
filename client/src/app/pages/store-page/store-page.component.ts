import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { HeaderComponent } from "@app/components/header/header.component";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import {
    BackgroundService,
    Background,
} from "@app/services/user-account/background/background.service";
import {
    AvatarsPurchaseService,
    Avatar,
} from "@app/services/user-account/avatars-purchase/avatars-purchase.service";
import { CommonModule } from "@angular/common";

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
        public backgroundService: BackgroundService,
        public avatarService: AvatarsPurchaseService
    ) {}

    async ngOnInit() {
        if (!this.socketService.isSocketAlive?.()) {
            await this.socketService.connect();
        }

        console.log("Store ngOnInit - Loading data...");
        await this.loadBackgrounds();
        await this.loadAvatars();
        await this.loadBalance();
        console.log(
            "Available backgrounds:",
            this.backgroundService.availableBackgrounds()
        );
        console.log(
            "Available avatars:",
            this.avatarService.availableAvatars()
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

    async loadAvatars() {
        try {
            this.isLoading = true;
            console.log("Fetching available avatars...");
            const avatars = await this.avatarService.getAvailableAvatars();
            console.log("Received avatars:", avatars);
            console.log(
                "Signal value:",
                this.avatarService.availableAvatars()
            );

            await this.avatarService.getOwnedAvatars();
            console.log(
                "Owned avatars:",
                this.avatarService.ownedPurchasableAvatars()
            );
        } catch (error) {
            console.error("Error loading avatars:", error);
            this.errorMessage = "Impossible de charger les avatars";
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

    async purchaseAvatar(avatar: Avatar) {
        if (avatar.owned) {
            this.errorMessage = "Vous possédez déjà cet avatar";
            return;
        }

        if (this.backgroundService.balance() < avatar.price) {
            this.errorMessage = "Solde insuffisant";
            return;
        }

        try {
            this.isLoading = true;
            this.errorMessage = "";

            const result = await this.avatarService.purchaseAvatar(
                avatar.url,
                avatar.price
            );

            // Update user account balance
            this.userAccountService.updateBalance(result.newBalance);

            // Reload avatars to update owned status
            await this.loadAvatars();
        } catch (error) {
            console.error("Error purchasing avatar:", error);
            this.errorMessage = "Échec de l'achat. Veuillez réessayer.";
        } finally {
            this.isLoading = false;
        }
    }
}