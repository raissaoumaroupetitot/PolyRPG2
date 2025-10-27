// settings-page.component.ts - Updated with theme loading
import { Component, effect, OnDestroy, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { CommonModule } from "@angular/common";
import { HeaderComponent } from "@app/components/header/header.component";
import { BackgroundService } from "@app/services/user-account/background/background.service";
import { ThemeService } from "@app/services/theme/theme.service";
import { Theme } from "@common/interfaces/theme";
import { AVATARS, REVERSED_MODIFY_USER_ERRORS } from "@app/constants";
import { ThemePurchaseService } from "@app/services/user-account/theme-purchase/theme-purchase.service";
import { TranslateModule, TranslateService } from "@ngx-translate/core";
import { LanguageSelectorComponent } from "@app/components/language-selector/language-selector.component";
import { FormBuilder, ReactiveFormsModule, Validators } from "@angular/forms";
import { MatFormFieldModule } from "@angular/material/form-field";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { MatSlideToggleModule } from "@angular/material/slide-toggle";
import { MatTabsModule } from "@angular/material/tabs";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import {
  ClientToServerEvent,
  ServerToClientEvent,
} from "@common/socket.events";
import { UserStatistics } from "@common/interfaces/user-statistics";
import { MatButtonModule } from "@angular/material/button";
import { MatInputModule } from "@angular/material/input";
import { MatCardModule } from "@angular/material/card";
import { MatDialog } from "@angular/material/dialog";
import { ConfirmationDialogComponent } from "@app/components/confirmation-dialog/confirmation-dialog.component";
import { MatIconModule } from "@angular/material/icon";
import { MatProgressSpinnerModule } from "@angular/material/progress-spinner";
import {
  LucideAngularModule,
  UserPen,
  Flag,
  Sword,
  Hourglass,
  Trophy,
} from "lucide-angular";
import { AvatarSelectorComponent } from "@app/components/avatar-selector/avatar-selector.component";
import { SimpleDialogComponent } from "@app/components/simple-dialog/simple-dialog.component";
import { FireStorageService } from "@app/services/user-account/fire-storage/fire-storage.service";

@Component({
  selector: "app-settings-page",
  standalone: true,
  imports: [
    HeaderComponent,
    RouterLink,
    CommonModule,
    TranslateModule,
    LanguageSelectorComponent,
    ReactiveFormsModule,
    MatFormFieldModule,
    MatSlideToggleModule,
    MatTabsModule,
    MatInputModule,
    MatButtonModule,
    MatCardModule,
    MatIconModule,
    MatProgressSpinnerModule,
    LucideAngularModule,
    AvatarSelectorComponent,
  ],
  templateUrl: "./settings-page.component.html",
  styleUrl: "./settings-page.component.scss",
})
export class SettingsPageComponent implements OnInit, OnDestroy {
  activeTab: "visual" | "account" | "statistics" = "visual";
  showPassword = false;
  userStats: UserStatistics | null = null;
  isEditing = false;
  isLoading = false;
  errorMessage = "";
  currentTheme: Theme = Theme.Gold;
  public Theme = Theme;
  avatars = AVATARS;

  readonly UserPen = UserPen;
  readonly Flag = Flag;
  readonly Sword = Sword;
  readonly Hourglass = Hourglass;
  readonly Trophy = Trophy;

  form = this.fb.group({
    email: ["", [Validators.required, Validators.email]],
    password: [
      "",
      [
        Validators.required,
        Validators.minLength(8),
        Validators.maxLength(20),
        Validators.pattern(/^\S*$/),
      ],
    ],
    username: [
      "",
      [
        Validators.required,
        Validators.minLength(3),
        Validators.maxLength(20),
        Validators.pattern(/^\S*$/),
      ],
    ],
    avatarURL: [""],
  });

  constructor(
    public backgroundService: BackgroundService,
    private themeService: ThemeService,
    public themePurchaseService: ThemePurchaseService,
    private dialog: MatDialog,
    private fb: FormBuilder,
    private userAccountService: UserAccountService,
    private socketService: SocketCommunicationService,
    private fireStorageService: FireStorageService,
    private translate: TranslateService
  ) {
    effect(() => {
      this.form.patchValue(this.userAccountService.accountDetails());
    });
  }

  async ngOnInit() {
    this.form.patchValue(this.userAccountService.accountDetails());
    await this.socketService.connect();
    this.socketService.send(ClientToServerEvent.GetUserStatistics);
    this.socketService.on(
      ServerToClientEvent.ModifyUserAccountErrorMessage,
      (errorMessage: string) => {
        console.error(errorMessage);
        this.showErrorMessage(
          this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
          this.translate.instant(REVERSED_MODIFY_USER_ERRORS[errorMessage]) ||
            errorMessage
        );
        this.isLoading = false;
      }
    );

    this.socketService.on<UserStatistics>(
      ServerToClientEvent.UserStatistics,
      (statistics: UserStatistics) => {
        console.log(statistics);
        this.userStats = {
          uid: statistics.uid,
          numOfClassicPartiesPlayed: statistics.numOfClassicPartiesPlayed,
          numOfCTFPartiesPlayed: statistics.numOfCTFPartiesPlayed,
          numOfPartiesWon: statistics.numOfPartiesWon,
          gameDurationsForPlayer: statistics.gameDurationsForPlayer,
        };
      }
    );
    this.socketService.on(
      ServerToClientEvent.ModifiedUserAccountSuccessfully,
      async () => {
        //   console.log('User account modified successfully:', uid);
        await this.userAccountService.fetchAccountDetailsAfterAuth();
        this.showErrorMessage(
          this.translate.instant("SETTINGS_PAGE.DIALOG.ACCOUNT_UPDATED_TITLE"),
          this.translate.instant("SETTINGS_PAGE.DIALOG.ACCOUNT_UPDATED_MESSAGE")
        );
        this.isLoading = false;
        this.isEditing = false;
      }
    );

    await this.loadBackgroundData();
    await this.loadThemeData();

    this.themeService.currentTheme$.subscribe((theme) => {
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
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.LOAD_THEME_DATA_FAILED")
      );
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
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.CHANGE_THEME_FAILED")
      );
    }
  }

  ngOnDestroy() {
    this.socketService.off(ServerToClientEvent.ModifyUserAccountErrorMessage);
    this.socketService.off(ServerToClientEvent.UserStatistics);
    this.socketService.off(ServerToClientEvent.ModifiedUserAccountSuccessfully);
  }

  get ownedThemeOptions() {
    const ownedThemes = this.themePurchaseService.ownedThemes();
    return this.themePurchaseService
      .availableThemes()
      .filter((option) => ownedThemes.includes(option.value));
  }

  async loadBackgroundData() {
    try {
      this.isLoading = true;
      await this.backgroundService.getOwnedBackgrounds();
      await this.backgroundService.getSelectedBackground();
    } catch (error) {
      console.error("Error loading background data:", error);
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.BACKGROUND_ERROR")
      );
    } finally {
      this.isLoading = false;
    }
  }

  async deleteAccount() {
    this.dialog.open(ConfirmationDialogComponent, {
      data: {
        title: this.translate.instant(
          "SETTINGS_PAGE.DIALOG.DELETE_ACCOUNT_TITLE"
        ),
        message: this.translate.instant(
          "SETTINGS_PAGE.DIALOG.DELETE_ACCOUNT_MESSAGE"
        ),
        onAgreed: await this.userAccountService.deleteUserAccount.bind(
          this.userAccountService
        ),
      },
    });
  }
  setActiveTab(tab: "visual" | "account" | "statistics") {
    this.activeTab = tab;
  }

  toggleEdit() {
    this.isEditing = !this.isEditing;
  }

  saveChanges() {
    if (this.form.invalid) return;
    const current = this.form.value;
    if (
      current.avatarURL ===
        this.userAccountService.accountDetails().avatarURL &&
      current.email === this.userAccountService.accountDetails().email &&
      current.password === this.userAccountService.accountDetails().password &&
      current.username === this.userAccountService.accountDetails().username
    ) {
      console.log("No changes detected. Update skipped.");
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.NO_CHANGES_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.NO_CHANGES_MESSAGE")
      );
      return;
    }

    this.isLoading = true;
    const { email, password, username, avatarURL } = this.form.value;
    this.userAccountService.updateAccountDetails(
      email!,
      password!,
      username!,
      avatarURL!
    );
  }

  discardChanges() {
    this.isEditing = false;
    if (
      !(
        this.form.value.avatarURL ===
          this.userAccountService.accountDetails().avatarURL ||
        this.form.value.avatarURL?.startsWith("./assets/images")
      )
    ) {
      this.fireStorageService.removeImage(this.form.value.avatarURL!);
    }
    this.form.patchValue(this.userAccountService.accountDetails());
  }

  onAvatarSelected($event: string) {
    this.form.patchValue({ avatarURL: $event });
  }

  formatDuration(durations: number[]): string {
    const avgGameDuration =
      durations.length > 0
        ? durations.reduce((sum, d) => sum + d, 0) / durations.length
        : 0;
    const hours = Math.floor(avgGameDuration / 3600);
    const minutes = Math.floor((avgGameDuration % 3600) / 60);
    const seconds = Math.floor(avgGameDuration % 60);
    return [
      hours.toString().padStart(2, "0"),
      minutes.toString().padStart(2, "0"),
      seconds.toString().padStart(2, "0"),
    ].join(":");
  }

  async selectBackground(backgroundUrl: string) {
    if (!this.isBackgroundOwned(backgroundUrl)) {
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.BACKGROUND_NOT_OWNED")
      );
      return;
    }

    try {
      this.isLoading = true;
      await this.backgroundService.selectBackground(backgroundUrl);
    } catch (error) {
      console.error("Error selecting background:", error);
      this.showErrorMessage(
        this.translate.instant("SETTINGS_PAGE.DIALOG.ERROR_TITLE"),
        this.translate.instant("SETTINGS_PAGE.DIALOG.SELECT_BACKGROUND_FAILED")
      );
    } finally {
      this.isLoading = false;
    }
  }

  isBackgroundOwned(backgroundUrl: string): boolean {
    return this.backgroundService.ownedBackgrounds().includes(backgroundUrl);
  }

  isBackgroundSelected(backgroundUrl: string): boolean {
    return this.backgroundService.selectedBackground() === backgroundUrl;
  }
  private showErrorMessage(title: string, message: string) {
    this.dialog.open(SimpleDialogComponent, {
      data: {
        title: title,
        messages: [message],
        options: [this.translate.instant("DIALOG.CLOSE")],
        confirm: false,
      },
    });
  }
}
