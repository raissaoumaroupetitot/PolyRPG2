import { Theme } from "@common/interfaces/theme";

// Constants for waiting page access code generation
export const ACCESS_CODE_LENGTH = 4;
export const MAX_ACCESS_CODE_VALUE = 10000;

// Constants for map-mocks
export enum TileType {
    Ground = 1,
    Ice = 2,
    Water = 3,
    Wall = 4,
    ClosedDoor = 5,
    OpenDoor = 6,
}


export const GENERATE_COUNT = 5;
export const BASE_36 = 36;
export const TILE_COUNT = 6;
export const DIMENSION = 20;
export const NB_PLAYERS = 6;
export const COLUMN_LENGTH = 2;
export const ROW_LENGTH = 2;

export const NO_ITEM = 0;
export const RANDOM_ITEM = 1;
export const DEFAULT_ACTION_POINT = 1;
export const MAX_ACTION_POINT = 2;

export const SMALL_MAP_PLAYERS = 2;
export const MEDIUM_MAP_PLAYERS = 4;

export const SIZE_SMALL_MAP = 10;
export const SIZE_MEDIUM_MAP = 15;

export const DEFAULT_DATE = new Date();

export const SPAWN_POINT_ID = 8;

// constants for timer
export const WARNING_TIME = 3;
export const STARTING_TIME = 3;
export const TURN_TIME = 30;
export const FIGHT_TIME = 5;
export const TWO_BOTS_FIGHT_TIME = 1;
export const NO_EVASION_TIME = 3;
export const NO_ATTACK_TIME = 25;
export const MILLISECONDS_IN_SECOND = 1000;

export const MOVEMENT_TIME = 150;
export const FALLING_PROBABILITY = 0.1;

export const BOT_NAVIGATION_RANDOM = 0.5;

export const SINGLE_PLAYER = 1;
export const ROLL_DURATION = 800;

// constants for tests
export const FORWARD_TIME = 1000;
export const RANDOM_INT = 5;
export const MAX_RANGE = 3000;
export const SIZE_LARGE_MAP = 20;

export const VICTORIES = 3;
export const EVASION_SUCCESS_RATE = 0.4;
export const END_COMBAT_DELAY = 2500;
export const PLAYER_FELL_DELAY = 2500;

export const DEFAULT_ATTRIBUTE = 4;
export const HIGH_ATTRIBUTE = 6;
export const EQUAL_ODDS_SUCCESS = 0.6;
export const EQUAL_ODDS_PROBABILITY = 0.5;
export const EQUAL_ODDS_FAIL = 0.4;

export const MIN_DICE_VALUE = 1;

export const SECS_IN_HOUR = 3600;
export const SECS_IN_MIN = 60;
export const MINS_IN_HOUR = 60;
export const MAX_GENERATION_VALUE = 1000000000;
export const DISCONNECTED_POSITION = { x: 100, y: 100 };

export const enum LogType {
    StartTurn = "TURN",
    GiveUp = "GIVE_UP",
    OpenDoor = "OPEN_DOOR",
    CloseDoor = "CLOSE_DOOR",
    StartCombat = "START_COMBAT",
    WinCombat = "WIN_COMBAT",
    EvadeCombatFail = "EVADE_COMBAT_FAIL",
    EvadeCombatSuccess = "EVADE_COMBAT_SUCCESS",
    NoWinnerCombat = "NO_WINNER_COMBAT",
    AttackFail = "ATTACK_FAIL",
    AttackSuccess = "ATTACK_SUCCESS",
}

export const ICE_TILE_PENALTY_VALUE = 2;
export const XIPHOS_ATTACK_BONUS = 2;
export const XIPHOS_DEFENSE_PENALTY = 1;
export const MAX_OBJECT_EFFECT = 2;
export const MIN_OBJECT_EFFECT = 1;
export const ADD_OBEJCT_EFFECT_FACTOR = 1;
export const REMOVE_OBEJECT_EFFECT_FACTOR = -1;
export const INVENTORY_SIZE = 2;

export const DEFAULT_COMBAT_RESULT = {
    attackValues: { diceValue: 0, total: 0 },
    defenseValues: { diceValue: 0, total: 0 },
};

export const MODES = ["CTF", "classique"];

export const BACKGROUNDS_CATALOG = [
    {
        url: "./assets/images/backgrounds/title_page_bgd16.jpg",
        price: 0,
        title: "Fond d'écran Athena par défaut",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd19.jpg",
        price: 1,
        title: "Fond d'écran Guerrier Spartan",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd20.jpg",
        price: 2,
        title: "Fond d'écran Dionysus",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd21.jpg",
        price: 3,
        title: "Fond d'écran Hades",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd22.jpg",
        price: 4,
        title: "Fond d'écran Persephone",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd23.jpg",
        price: 5,
        title: "Fond d'écran Apollo",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd24.jpg",
        price: 6,
        title: "Fond d'écran Athena",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd25.jpg",
        price: 7,
        title: "Fond d'écran Hephaestus",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd26.jpg",
        price: 8,
        title: "Fond d'écran Hermes",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd27.jpg",
        price: 9,
        title: "Fond d'écran Demeter",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd28.jpg",
        price: 10,
        title: "Fond d'écran Artemis",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd29.jpg",
        price: 11,
        title: "Fond d'écran Poseidon",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd30.jpg",
        price: 12,
        title: "Fond d'écran Hera",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd31.jpg",
        price: 13,
        title: "Fond d'écran Zeus",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd32.jpg",
        price: 14,
        title: "Fond d'écran Hestia",
    },
    {
        url: "./assets/images/backgrounds/title_page_bgd33.jpg",
        price: 15,
        title: "Fond d'écran Ares",
    },
];


export const PURCHASABLE_AVATARS = [
    {
        id: 21,
        name: "Dionysus",
        src: "./assets/images/characters/Dionysus.webp",
        price: 20,
        title: "Avatar Dionysus",
        isTaken: false,
    },
    {
        id: 22,
        name: "Hades",
        src: "./assets/images/characters/Hades.webp",
        price: 20,
        title: "Avatar Hades",
        isTaken: false,
    },
    {
        id: 23,
        name: "Persephone",
        src: "./assets/images/characters/Persephone.webp",
        price: 20,
        title: "Avatar Persephone",
        isTaken: false,
    },
];


export const THEMES_CATALOG = [
    {
        theme: Theme.Gold,
        price: 0,
        title: "Or",
    },
    {
        theme: Theme.Blue,
        price: 0,
        title: "Sapphire",
    },
    {
        theme: Theme.Emerald,
        price: 1,
        title: "Émeraude",
    },
    {
        theme: Theme.Ruby,
        price: 2,
        title: "Rubis",
    },
    {
        theme: Theme.Amethyst,
        price: 3,
        title: "Améthyste",
    },
    {
        theme: Theme.Obsidian,
        price: 4,
        title: "Obsidienne",
    },
    {
        theme: Theme.Copper,
        price: 5,
        title: "Cuivre",
    },
    {
        theme: Theme.Cyberpunk,
        price: 6,
        title: "Cyberpunk",
    },
    {
        theme: Theme.Arctic,
        price: 7,
        title: "Arctique",
    },
    {
        theme: Theme.Aqua,
        price: 8,
        title: "Aqua",
    },
    {
        theme: Theme.McDonalds,
        price: 9,
        title: "McDonalds",
    },
    {
        theme: Theme.Magenta,
        price: 10,
        title: "Magenta",
    },
]