import { GlobalPostGameStat, GlobalStatType } from '@common/interfaces/global-post-game-stats';
import { PlayerStatType, PostGameStat } from '@common/interfaces/post-game-stat';
import { Theme, ThemeOption } from '@common/interfaces/theme';

export const MAX_INVENTORY_ITEMS = 2;

// Constants for the number of items and spawn points for each type of map
export const MIN_NB_ITEMS = 2;
export const NB_ITEMS_SMALL_MAP = 2;
export const NB_ITEMS_MEDIUM_MAP = 4;
export const NB_ITEMS_LARGE_MAP = 6;

// Constants for the height/width of each type of map
export const SIZE_SMALL_MAP = 10;
export const SIZE_MEDIUM_MAP = 15;
export const SIZE_LARGE_MAP = 20;
export const TEST_INVALID_SIZE = 12;

// Constants for edition page input min/max lengths
export const MIN_LEN_MAP_TITLE = 3;
export const MAX_LEN_MAP_TITLE = 30;
export const MIN_LEN_MAP_DESCRIPTION = 10;
export const MAX_LEN_MAP_DESCRIPTION = 128;

// To validate a door position on a map
export const DIRECTIONS = [
    { x: 0, y: 1 },
    { x: 1, y: 0 },
    { x: 0, y: -1 },
    { x: -1, y: 0 },
];

export const OBJECT_COUNT_MAP: { [key: string]: number } = {
    small: NB_ITEMS_SMALL_MAP,
    medium: NB_ITEMS_MEDIUM_MAP,
    large: NB_ITEMS_LARGE_MAP,
};

// Constants for initial count of game objects
export const ITEM_COUNT = 1;

// export enum ObjectType {
//     Trident = 1,
//     Armor = 2,
//     Sandal = 3,
//     Lightning = 4,
//     Xiphos = 5,
//     Kunee = 6,
//     Random = 7,
//     Spawn = 8,
//     Hestia = 9,
//     Zeus = 10,
//     Hera = 11,
//     Poseidon = 12,
//     Artemis = 13,
//     Demeter = 14,
//     Hermes = 15,
//     Athena = 16,
//     Hephaestus = 17,
//     Apollo = 18,
//     Ares = 19,
//     Aphrodite = 20,
//     Persephone = 21,
//     Hades = 22,
//     Dyonysus = 23,
//     Flag = 24,
// }

export enum ObjectType {
    Trident = 1,
    Armor = 2,
    Sandal = 3,
    Lightning = 4,
    Xiphos = 5,
    Kunee = 6,
    Random = 7,
    Spawn = 8,
    Hestia = 9,
    Zeus = 10,
    Hera = 11,
    Poseidon = 12,
    Artemis = 13,
    Demeter = 14,
    Hermes = 15,
    Athena = 16,
    Hephaestus = 17,
    Apollo = 18,
    Ares = 19,
    Aphrodite = 20,
    Flag = 21,
    Dionysus = 22,
    Hades = 23,
    Persephone = 24,
}

// For no object in grid
export const NO_OBJECT = 0;

// Constants for the size of the dialob box for the creation of a map
export const WIDTH_DIALOG = '40%';
export const HEIGHT_DIALOG = '50%';

// Constants for tests
export const NO_ITEM = 0;
export const RANDOM_ITEM = 1;

// Constants for the map validation to check all the necessary stuff
export const CHECK_BEFORE_SAVING_DELAY = 500;
export const VALIDATION_DURATION = 500;

export const TEST_VALIDATION_DURATION = 1200;

// Constant for the time of the snackbar message
export const MESSAGE_DURATION_ERROR = 4000;
export const MESSAGE_DURATION_CHARACTER_FORM = 2000;
export const MESSAGE_DURATION_SAVE_CHOICE = 3000;
export const MESSAGE_DURATION_VALIDATION_ERROR = 2000;

// Constant for the padding length of the date
export const PAD_LENGTH = 2;

// Constants for attribut values
export const DEFAULT_ATTRIBUTE = 4;
export const HIGH_ATTRIBUTE = 6;
export const DICE_4 = '4 + (1-4)';
export const DICE_6 = '4 + (1-6)';
export const DEFAULT_ACTION_POINT = 1;
export const MAX_ACTION_POINT = 2;
export const DEFAULT_EVASION_POINT = 2;

// Constants for the maximum size of a file
export const BYTES_PER_KILOBYTE = 1024;
export const MAX_FILE_SIZE_MB = 5;
export const MAX_FILE_SIZE_BYTES = MAX_FILE_SIZE_MB * BYTES_PER_KILOBYTE * BYTES_PER_KILOBYTE;

export enum ErrorMessages {
    MissingAttributes = 'Veuillez sélectionner les valeurs des attributs souhaités',
    MissingName = 'Veuillez entrer un nom de personnage',
    MissingAvatar = 'Veuillez sélectionner un avatar',
    NameWithSpace = 'Le nom ne peut pas contenir des espaces',
    TitleInvalidLength = '- Le titre de la carte doit avoir une longueur entre 3 et 30 caractères et ne pas uniquement contenir des espaces',
    NameAlreadyExists = '- Une carte avec le même nom existe déjà',
    InvalidFile = '- Le fichier est invalide',
    InvalidTilesDimensions = '- Les dimensions des tuiles sont invalides',
    InvalidDimension = '- Les dimensions de la carte sont invalides',
    InvalidTileType = '- Un ou plusieurs types de tuiles sont invalides',
    InvalidObjectType = "- Un ou plusieurs types d'objets sont invalides",
    InvalidNbFlags = '- Il doit y avoir exactement un drapeau sur la carte',
    FileTooLarge = '- Le fichier est trop volumineux',
    InvalidMode = '- Le mode de jeu est invalide',
    InvalidNbPlayers = '- Le nombre de joueurs est invalide pour la taille de la carte sélectionnée',
    InvalidNbObjects = "- Le nombre d'objets est invalide pour la taille de la carte sélectionnée",
}

// Constants for timer component
export const TOTAL_TIME = 60;
export const WARNING_TIME = 3;
export const TIMER_RADIUS = 45;
export const MILLISECONDS_IN_SECOND = 1000;
export const TIMER_CENTER_POSITION = 50;
export const ATTACK_TIME = 5;

export const TEMP_DIALOG_DURATION = 1500;
export const LONG_TEMP_DIALOG_DURATION = 4500;
export const EVADE_SUCCES_RATE = 0.4;
export const COMBAT_TURN_LENGTH = 5;
export const SHORT_COMBAT_TURN_LENGTH = 3;

export const ROLL_DURATION = 800;

export const INIT_DISPLAY_DELAY = 50;
export const EXIT_COMBAT_DELAY = 4000;
export const INACTIVE_DICE_DELAY = 200;
export const DISPLAY_TEXT_DELAY = 300;
export const ATTACK_DELAY = 1200;
export const TURN_DIALOG_DELAY = 1000;
export const START_TURN_TIMER_DELAY = 2000;
export const DISPLAY_DICE_DELAY = 1300;
export const ROLL_DICE_DELAY = 4000;

export const FAIL_EVASION_RANDOM_NUM = 0.5;
export const SUCCES_EVASION_RANDOM_NUM = 0.1;
export const TIMER_ARC_WIDTH = 5;

// Constants for random generation
export const MAX_GENERATION_VALUE = 1000000000;

// Constants for timer
export const STARTING_TIME = 3;
export const TURN_TIME = 30;

// Constants for main page test
export const NUMBER_OF_TEAM_MEMBERS = 6;

// Constants for tiles button in map editor
export enum TileId {
    Water = 'water-tile',
    Ice = 'ice-tile',
    Wall = 'wall-tile',
    Door = 'door-tile',
}
export enum TileButtonName {
    Water = 'Eau',
    Ice = 'Glace',
    Door = 'Porte',
    Wall = 'Mur',
}

export enum TileClass {
    Water = 'water',
    Ice = 'ice',
    Door = 'door',
    Wall = 'wall',
}

export const NAVIGATION_DELAY = 150;

// Maximum number of players in a room
export const MAX_PLAYER_SMALL_MAP = 2;
export const MAX_PLAYER_MEDIUM_MAP = 4;
export const MAX_PLAYER_LARGE_MAP = 6;

// Constants for the maximum number of players for each type of map
export const MAX_NUMBER_PLAYER: { [key: string]: number } = {
    small: MAX_PLAYER_SMALL_MAP,
    medium: MAX_PLAYER_MEDIUM_MAP,
    large: MAX_PLAYER_LARGE_MAP,
};

// Constant for the minimum number of players for each type of map
export const MIN_NUMBER_PLAYER = 2;

// Constant for only player
export const SINGLE_PLAYER = 1;

// Constants for dialog
export enum DialogOptions {
    Close = 'Fermer',
    Confirm = 'Confirmer',
    Cancel = 'Annuler',
    Quit = 'Quitter',
    Stay = 'Rester',
}
export enum DialogTitle {
    StartGame = 'Débuter la partie',
    GameCanceled = 'Partie annulée',
    QuitGame = 'Abandonner la partie',
    KickedOut = 'Vous avez été exclu de la partie',
    DrawGame = 'Partie nulle',
    EndTurn = 'Fin de votre tour',
    EndGame = 'Fin de la partie',
    EndFight = 'Fin du combat',
    DefaultFightWin = 'Abandon de partie',
    SuccessEvasion = 'Évasion réussie',
    MaxPlayers = 'Nombre de joueurs maximal atteint',
    AddBotWhenLocked = 'Partie vérrouillée',
    ItemExchange = 'Échanger un objet',
    QuitPostGameLobby = "Retourner à la page d'accueil",
}

export enum DialogMessages {
    NotEnoughPlayers = `Il faut au moins ${MIN_NUMBER_PLAYER} joueurs pour commencer la partie`,
    ConfirmStartGame = 'Êtes-vous certains de vouloir débuter la partie?',
    RoomLocked = 'Il faut verrouiller la salle afin de commencer la partie',
    QuitGame = 'Voulez-vous quitter la partie ?',
    KickedOut = "L'administrateur a décidé de vous retirer de la partie. Vous allez être redirigé vers l'accueil.",
    DrawGame = "Tous les joueurs ont abandonné. Vous aller être redirigé vers l'accueil.",
    Fell = 'Vous avez glissé sur la glace. Votre tour est terminé.',
    EndFight = 'Le combat est terminé. Le gagnant du combat est ',
    DefaultFightWin = "L'adversaire a abandonné la partie. Vous gagnez par défaut le combat.",
    MaxPlayers = "Vous ne pouvez plus d'ajouter de joueurs virtuels",
    AddBotWhenLocked = "Déverrouillez la salle d'attente avant d'ajouter un joueur virtuel",
    QuitPostGameLobby = 'Vous quitteriez la page de fin de partie',
}
export enum DialogResult {
    Right = 'right',
    Left = 'left',
    Close = 'close',
}

export const INVALID_TILES_TYPE = 999;

export const INFO_DIALOG_TIME = 2500;

export const SECS_IN_HOUR = 3600;
export const SECS_IN_MIN = 60;
export const MINS_IN_HOUR = 60;

export const TOTAL_PERCENTAGE = 100;

export const VICTORIES_FOR_WIN = 3;

export const PLAYER_STAT_TYPES: PostGameStat[] = [
    {
        id: 0,
        key: PlayerStatType.Combats,
        displayText: 'Combats',
        explanations: 'Nombre de combats participés par le joueur',
    },
    {
        id: 1,
        key: PlayerStatType.Victories,
        displayText: 'V/É/D',
        explanations: 'Résultats des combats du joueur sous la forme victoires/évasions/défaites',
    },
    {
        id: 2,
        key: PlayerStatType.DamageDealt,
        displayText: 'Dégats infligés',
        explanations: 'Nombre de points de dégats infligés sur les joueurs adverses',
    },
    {
        id: 3,
        key: PlayerStatType.DamageTaken,
        displayText: 'Dégats subis',
        explanations: 'Nombre de points de dégats subis par le joueur',
    },
    {
        id: 4,
        key: PlayerStatType.ItemsObtained,
        displayText: 'Objets ramassés',
        explanations: "Nombre d'objets distincts ramassés par le joueur au cours de la partie",
    },
    {
        id: 5,
        key: PlayerStatType.TilesVisited,
        displayText: '%tuiles visités',
        explanations: 'Pourcentage des tuiles de terrain visités par le joueur',
    },
];

export const GLOBAL_STAT_TYPES: GlobalPostGameStat[] = [
    {
        id: 0,
        key: GlobalStatType.GameDuration,
        displayText: 'Durée de la partie',
        explanations: "Temps écoulé depuis le début de la partie jusqu'à la fin de la partie",
    },
    {
        id: 1,
        key: GlobalStatType.Turns,
        displayText: 'Nombre de tours',
        explanations: 'Somme des tours de tous les joueurs de cette partie',
    },
    {
        id: 2,
        key: GlobalStatType.GlobalTilesVisited,
        displayText: '% tuiles visitées global',
        explanations: 'Pourcentage des tuiles de terrain visitées par au moins un joueur',
    },
    {
        id: 3,
        key: GlobalStatType.DoorsInteracted,
        displayText: '% portes interagies',
        explanations: 'Pourcentage des portes ayant été manipulées au moins une fois',
    },
    {
        id: 4,
        key: GlobalStatType.NbFlagBearers,
        displayText: 'détenteurs de drapeau',
        explanations: 'Nombre de joueurs différents ayant détenu le drapeau (si applicable)',
    },
];

export enum SortOrder {
    Unsorted = 'unsorted',
    Ascending = 'ascending',
    Descending = 'descending',
}

export const WINNER_PRIZE = 100;
export const LOSER_PRIZE = 20;

export const AVATARS: string[] = [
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

export const THEMES_CATALOG: ThemeOption[] = [
    { id: 0, value: Theme.Gold, label: 'Or (Par défaut)', colorClass: 'gold', price: 10, owned: true },
    { id: 1, value: Theme.Blue, label: 'Bleu ciel', colorClass: 'blue', price: 10, owned: false },
    { id: 2, value: Theme.Emerald, label: 'Émeraude', colorClass: 'emerald', price: 10, owned: false },
    { id: 3, value: Theme.Ruby, label: 'Rubis', colorClass: 'ruby', price: 10, owned: false },
    { id: 4, value: Theme.Amethyst, label: 'Améthyste', colorClass: 'amethyst', price: 10, owned: false },
    { id: 5, value: Theme.Obsidian, label: 'Obsidienne', colorClass: 'obsidian', price: 10, owned: false },
    { id: 6, value: Theme.Copper, label: 'Cuivre', colorClass: 'copper', price: 10, owned: false },
    { id: 7, value: Theme.Cyberpunk, label: 'Cyberpunk', colorClass: 'cyberpunk', price: 10, owned: false },
    { id: 8, value: Theme.Arctic, label: 'Arctique', colorClass: 'arctic', price: 10, owned: false },
    { id: 9, value: Theme.Aqua, label: 'Aqua', colorClass: 'aqua', price: 10, owned: false },
    { id: 10, value: Theme.McDonalds, label: 'McDonalds', colorClass: 'mcdonalds', price: 10, owned: false },
    { id: 11, value: Theme.Magenta, label: 'Magenta', colorClass: 'magenta', price: 10, owned: false },

    { id: 12, value: Theme.MyEyesBleed, label: 'Mes yeux saignent', colorClass: 'my-eyes-bleed', price: 10, owned: false },

    { id: 13, value: Theme.Sapphire, label: 'Saphir', colorClass: 'sapphire', price: 10, owned: false },
    { id: 14, value: Theme.SapphireCrimson, label: 'Saphir Cramoisi', colorClass: 'sapphire-crimson', price: 10, owned: false },
    { id: 15, value: Theme.VerdantAmethyst, label: 'Améthyste verdoyante', colorClass: 'verdant-amethyst', price: 10, owned: false },

    { id: 16, value: Theme.DarkFlat, label: 'Sombre Plat', colorClass: 'dark-flat', price: 10, owned: false },
    { id: 17, value: Theme.GoldFlat, label: 'Or Plat', colorClass: 'gold-flat', price: 10, owned: false },
    { id: 18, value: Theme.NavyFlat, label: 'Bleu Marine Plat', colorClass: 'navy-flat', price: 10, owned: false },
    { id: 19, value: Theme.GreenFlat, label: 'Vert Plat', colorClass: 'green-flat', price: 10, owned: false },
    { id: 20, value: Theme.RedFlat, label: 'Rouge Plat', colorClass: 'red-flat', price: 10, owned: false },
];