// theme.service.ts
import { Injectable } from '@angular/core';
import { BehaviorSubject, Observable } from 'rxjs';

export enum Theme {
  Gold = 'gold',
  Blue = 'blue',
  Emerald = 'emerald',
  Ruby = 'ruby',
  Amethyst = 'amethyst',
  SapphireLight = 'sapphire-light',
  CrimsonLight = 'crimson-light',
  Obsidian = 'obsidian',
  Copper = 'copper',
  RoseQuartz = 'rose-quartz',
  Cyberpunk = 'cyberpunk',
  Arctic = 'arctic',
}

export interface ThemeOption {
  value: Theme;
  label: string;
  colorClass: string;
}

@Injectable({
  providedIn: 'root'
})
export class ThemeService {
  private readonly THEME_KEY = 'app-theme';
  private currentThemeSubject: BehaviorSubject<Theme>;
  public currentTheme$: Observable<Theme>;

  constructor() {
    const savedTheme = this.getSavedTheme();
    this.currentThemeSubject = new BehaviorSubject<Theme>(savedTheme);
    this.currentTheme$ = this.currentThemeSubject.asObservable();
    this.applyTheme(savedTheme);
  }

  private getSavedTheme(): Theme {
    const saved = localStorage.getItem(this.THEME_KEY) as Theme;
    // Check if the saved theme is valid
    return Object.values(Theme).includes(saved) ? saved : Theme.Gold;
  }

  public setTheme(theme: Theme): void {
    this.currentThemeSubject.next(theme);
    localStorage.setItem(this.THEME_KEY, theme);
    this.applyTheme(theme);
  }

  public getCurrentTheme(): Theme {
    return this.currentThemeSubject.value;
  }

  private applyTheme(theme: Theme): void {
    // Remove all theme attributes first
    Object.values(Theme).forEach(t => {
      document.body.classList.remove(`theme-${t}`);
    });
    
    // Apply the new theme
    document.body.setAttribute('data-theme', theme);
    document.body.classList.add(`theme-${theme}`);
  }

  public getAllThemes(): Theme[] {
    return Object.values(Theme);
  }
}