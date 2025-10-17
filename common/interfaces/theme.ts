export enum Theme {
  Gold = 'gold',
  Blue = 'blue',
  Emerald = 'emerald',
  Ruby = 'ruby',
  Amethyst = 'amethyst',
  Obsidian = 'obsidian',
  Copper = 'copper',
  Cyberpunk = 'cyberpunk',
  Arctic = 'arctic',
  Aqua = 'aqua',
  McDonalds = 'mcdonalds',
  Magenta = 'magenta',
}

export interface ThemeOption {
  value: Theme;
  label: string;
  colorClass: string;
}