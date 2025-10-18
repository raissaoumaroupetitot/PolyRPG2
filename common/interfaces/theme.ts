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
  Sapphire = 'sapphire',
  SapphireCrimson = 'crimson-sapphire',
  VerdantAmethyst = 'verdant-amethyst',

  DarkFlat = 'dark-flat',
  GoldFlat = 'gold-flat',
  NavyFlat = 'navy-flat',
  GreenFlat = 'green-flat',
  RedFlat = 'red-flat',
  MyEyesBleed = 'my-eyes-bleed',
}

export interface ThemeOption {
  id: number;
  value: Theme;
  label: string;
  colorClass: string;
  price: number;
  owned: boolean;
}