// settings-page.component.ts - Updated with theme loading
import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { CommonModule } from "@angular/common";
import { HeaderComponent } from "@app/components/header/header.component";
import { BackgroundService } from "@app/services/user-account/background/background.service";
import { ThemeService } from "@app/services/theme/theme.service";
import { Theme } from '@common/interfaces/theme';
import { AVATARS } from "@app/constants";
import { ThemePurchaseService } from "@app/services/user-account/theme-purchase/theme-purchase.service";
import { TranslateModule } from "@ngx-translate/core";
import { LanguageSelectorComponent } from "@app/components/language-selector/language-selector.component";

@Component({
    selector: "app-settings-page",
    standalone: true,
    imports: [HeaderComponent, RouterLink, CommonModule, TranslateModule, LanguageSelectorComponent],
    templateUrl: "./settings-page.component.html",
    styleUrl: "./settings-page.component.scss",
})
export class SettingsPageComponent implements OnInit {
    activeTab: "visual" | "account" = "visual";
    isEditing = false;
    isLoading = false;
    errorMessage = "";
    currentTheme: Theme = Theme.Gold;
    public Theme = Theme;
    avatars = AVATARS;

    constructor(
        public backgroundService: BackgroundService,
        private themeService: ThemeService,
        public themePurchaseService: ThemePurchaseService
    ) {}

    async ngOnInit() {
        await this.loadBackgroundData();
        await this.loadThemeData();
        
        this.themeService.currentTheme$.subscribe(theme => {
            this.currentTheme = theme;
        });
    }

    async loadThemeData() {
        try {
            this.isLoading = true;
            await this.themePurchaseService.getOwnedThemes();
            await this.themePurchaseService.getSelectedTheme();
        } catch (error) {
            console.error("Error loading theme data:", error);
            this.errorMessage = "Impossible de charger les thèmes";
        } finally {
            this.isLoading = false;
        }
    }

    async setTheme(theme: Theme): Promise<void> {
        try {
            this.themeService.setTheme(theme);
            await this.themePurchaseService.selectTheme(theme);
        } catch (error) {
            console.error("Error setting theme:", error);
            this.errorMessage = "Impossible de changer le thème";
        }
    }

    get ownedThemeOptions() {
        const ownedThemes = this.themePurchaseService.ownedThemes();
        return this.themePurchaseService.availableThemes().filter(option => 
            ownedThemes.includes(option.value)
        );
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