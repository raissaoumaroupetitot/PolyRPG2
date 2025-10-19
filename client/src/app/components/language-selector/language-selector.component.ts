import { Component } from '@angular/core';
import { CommonModule } from '@angular/common';
import { TranslateModule, TranslateService } from '@ngx-translate/core';

interface Language {
  code: string;
  name: string;
}

@Component({
  selector: 'app-language-selector',
  standalone: true,
  imports: [CommonModule, TranslateModule],
  templateUrl: './language-selector.component.html',
  styleUrl: './language-selector.component.scss'
})
export class LanguageSelectorComponent {
  isOpen = false;
  
  languages: Language[] = [
    { code: 'en', name: 'English' },
    { code: 'fr', name: 'Français' },
    { code: 'cn', name: '中文' },
    // { code: 'es', name: 'Español' },
    // { code: 'de', name: 'Deutsch' },
    // { code: 'it', name: 'Italiano' },
    // { code: 'pt', name: 'Português' },
  ];

  constructor(public translateService: TranslateService) {}

  get currentLanguage(): Language | undefined {
    return this.languages.find(
      lang => lang.code === this.translateService.currentLang
    );
  }

  toggleDropdown(): void {
    this.isOpen = !this.isOpen;
  }

  switchLanguage(langCode: string): void {
    this.translateService.use(langCode);
    this.isOpen = false;
  }
}