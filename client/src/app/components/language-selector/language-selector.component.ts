import { Component, OnInit } from '@angular/core';
import { CommonModule } from '@angular/common';
import { TranslateModule, TranslateService } from '@ngx-translate/core';
import { LanguageService } from '@app/services/user-account/language/language.service';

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
export class LanguageSelectorComponent implements OnInit {
  isOpen = false;
  isLoading = false;
  
  languages: Language[] = [
    { code: 'en', name: 'English' },
    { code: 'fr', name: 'Français' },
    { code: 'es', name: 'Español' },
    { code: 'cn', name: '中文' },
    { code: 'ar', name: 'عربي' },
    { code: 'kr', name: '한국인'},
    { code: 'jp', name: '日本語' },
    { code: 'ru', name: 'русский'},
    { code: 'de', name: 'Deutsch' },
    { code: 'gk', name: 'ελληνικά' },
  ];

  constructor(
    public translateService: TranslateService,
    private languageService: LanguageService
  ) {}

  async ngOnInit(): Promise<void> {
    await this.loadUserLanguage();
  }

  get currentLanguage(): Language | undefined {
    return this.languages.find(
      lang => lang.code === this.translateService.currentLang
    );
  }

  toggleDropdown(): void {
    this.isOpen = !this.isOpen;
  }

  async switchLanguage(langCode: string): Promise<void> {
    this.isLoading = true;
    
    try {
      // Save to backend
      const response = await this.languageService.setSelectedLanguage(langCode);
      
      // Update translation service
      this.translateService.use(langCode);
      this.isOpen = false;
      console.log('Language updated:', response.message);
    } catch (error) {
      console.error('Error updating language:', error);
      // Still update locally even if backend fails
      this.translateService.use(langCode);
      this.isOpen = false;
    } finally {
      this.isLoading = false;
    }
  }

  private async loadUserLanguage(): Promise<void> {
    try {
      const selectedLanguage = await this.languageService.getSelectedLanguage();
      if (selectedLanguage) {
        this.translateService.use(selectedLanguage);
      }
    } catch (error) {
      console.error('Error loading user language:', error);
      // Fall back to default language
      const defaultLang = this.translateService.defaultLang || 'en';
      this.translateService.use(defaultLang);
    }
  }
}