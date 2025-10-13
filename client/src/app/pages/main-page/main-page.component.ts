import { Component, OnInit } from "@angular/core";
import { RouterLink } from "@angular/router";
import { HeaderComponent } from "@app/components/header/header.component";
import { BackgroundService } from "@app/services/user-account/background/background.service";
import { CommonModule } from "@angular/common";

interface MenuItem {
  route: string;
  label: string;
}

@Component({
  selector: "app-main-page",
  standalone: true,
  templateUrl: "./main-page.component.html",
  styleUrls: ["./main-page.component.scss"],
  imports: [
    CommonModule,
    RouterLink,
    HeaderComponent,
  ],
})
export class MainPageComponent implements OnInit {
  backgroundImageUrl = '';
  
  readonly menuItems: MenuItem[] = [
    { route: '/game-creation', label: 'Créer une partie' },
    { route: '/administration', label: 'Administrer les jeux' },
    { route: '/join-game', label: 'Joindre une partie' }
  ];

  constructor(private backgroundService: BackgroundService) {}

  async ngOnInit(): Promise<void> {
    try {
      const selectedBg = await this.backgroundService.getSelectedBackground();
      if (selectedBg) {
        await this.preloadImage(selectedBg);
        this.backgroundImageUrl = selectedBg;
      }
    } catch (error) {
      console.error('Failed to load background:', error);
    }
  }

  private preloadImage(url: string): Promise<void> {
    return new Promise((resolve, reject) => {
      const img = new Image();
      img.onload = () => resolve();
      img.onerror = () => {
        console.error('Failed to preload image:', url);
        reject();
      };
      img.src = url;
    });
  }
}