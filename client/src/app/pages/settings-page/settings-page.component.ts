import { Component } from "@angular/core";
import { RouterLink } from "@angular/router";
import { CommonModule } from "@angular/common";
import { HeaderComponent } from "@app/components/header/header.component";

@Component({
    selector: "app-settings-page",
    standalone: true,
    imports: [HeaderComponent, RouterLink, CommonModule],
    templateUrl: "./settings-page.component.html",
    styleUrl: "./settings-page.component.scss",
})
export class SettingsPageComponent {
    activeTab: "visual" | "account" = "visual";
    isEditing = false;

    avatars: string[] = [
        "./assets/images/characters/Aphrodite.webp",
        "./assets/images/characters/Apollo.webp",
        "./assets/images/characters/Ares.webp",
        "./assets/images/characters/Artemis.webp",
        "./assets/images/characters/Athena.webp",
        "./assets/images/characters/Demeter.webp",
        "./assets/images/characters/Hephaestus.webp",
        "./assets/images/characters/Hera.webp",
        "./assets/images/characters/Hermes.webp",
        "./assets/images/characters/Hestia.webp",
        "./assets/images/characters/Poseidon.webp",
        "./assets/images/characters/Zeus.webp",
    ];

    backgrounds: string[] = [
        "./assets/images/backgrounds/title_page_bgd17.jpg",
        "./assets/images/backgrounds/title_page_bgd19.jpg",
        "./assets/images/backgrounds/title_page_bgd20.jpg",
        "./assets/images/backgrounds/title_page_bgd21.jpg",
    ];

    setActiveTab(tab: "visual" | "account") {
        this.activeTab = tab;
    }

    toggleEdit() {
        this.isEditing = !this.isEditing;
    }

    saveChanges() {
        this.isEditing = false;
        // Logic will be implemented later
    }

    discardChanges() {
        this.isEditing = false;
        // Logic will be implemented later
    }

    uploadProfilePicture() {
        // Logic will be implemented later
    }
}
