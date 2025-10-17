import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { CommonModule } from "@angular/common";
import { HeaderComponent } from "@app/components/header/header.component";
import { BackgroundService } from "@app/services/user-account/background/background.service";
import { Theme, ThemeOption, ThemeService } from "@app/services/theme/theme.service";

@Component({
    selector: "app-settings-page",
    standalone: true,
    imports: [HeaderComponent, RouterLink, CommonModule],
    templateUrl: "./settings-page.component.html",
    styleUrl: "./settings-page.component.scss",
})
export class SettingsPageComponent implements OnInit {
    activeTab: "visual" | "account" = "visual";
    isEditing = false;
    isLoading = false;
    errorMessage = "";
    currentTheme: Theme = Theme.Gold;
    public Theme = Theme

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

    themeOptions: ThemeOption[] = [
        { value: Theme.Gold, label: 'Or (Par défaut)', colorClass: 'gold' },
        { value: Theme.Blue, label: 'Bleu', colorClass: 'blue' },
        { value: Theme.Emerald, label: 'Émeraude', colorClass: 'emerald' },
        { value: Theme.Ruby, label: 'Rubis', colorClass: 'ruby' },
        { value: Theme.Amethyst, label: 'Améthyste', colorClass: 'amethyst' },
        { value: Theme.SapphireLight, label: 'Saphir Clair', colorClass: 'sapphire-light' },
        { value: Theme.CrimsonLight, label: 'Cramoisi Clair', colorClass: 'crimson-light' },
        { value: Theme.Obsidian, label: 'Obsidienne', colorClass: 'obsidian' },
        { value: Theme.Copper, label: 'Cuivre', colorClass: 'copper' },
        { value: Theme.RoseQuartz, label: 'Quartz Rose', colorClass: 'rose-quartz' },
        { value: Theme.Cyberpunk, label: 'Cyberpunk', colorClass: 'cyberpunk' },
        { value: Theme.Arctic, label: 'Arctique', colorClass: 'arctic' },
    ];

    constructor(public backgroundService: BackgroundService, private themeService: ThemeService) {}

    async ngOnInit() {
        await this.loadBackgroundData();
        this.themeService.currentTheme$.subscribe(theme => {
            this.currentTheme = theme;
        });
    }

    setTheme(theme: Theme): void {
        this.themeService.setTheme(theme);
    }

    async loadBackgroundData() {
        try {
            this.isLoading = true;
            await this.backgroundService.getOwnedBackgrounds();
            await this.backgroundService.getSelectedBackground();
        } catch (error) {
            console.error("Error loading background data:", error);
            this.errorMessage = "Impossible de charger les fonds d'écran";
        } finally {
            this.isLoading = false;
        }
    }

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

    async selectBackground(backgroundUrl: string) {
        if (!this.isBackgroundOwned(backgroundUrl)) {
            this.errorMessage = "Vous ne possédez pas ce fond d'écran";
            return;
        }

        try {
            this.isLoading = true;
            this.errorMessage = "";
            await this.backgroundService.selectBackground(backgroundUrl);
        } catch (error) {
            console.error("Error selecting background:", error);
            this.errorMessage = "Impossible de sélectionner ce fond d'écran";
        } finally {
            this.isLoading = false;
        }
    }

    isBackgroundOwned(backgroundUrl: string): boolean {
        return this.backgroundService
            .ownedBackgrounds()
            .includes(backgroundUrl);
    }

    isBackgroundSelected(backgroundUrl: string): boolean {
        return this.backgroundService.selectedBackground() === backgroundUrl;
    }
}
