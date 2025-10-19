export interface TempUser {
    id: number;
    username: string;
    profilePicture: string;
}

// Temporary, we'll use the real Channel object later
export interface Channel {
    id: number;
    name: string;
    isRemovable?: boolean;
    photo?: string;
}

export const FRIENDS: TempUser[] = [
    {
        id: 1,
        username: "Messi",
        profilePicture: "./assets/images/characters/Artemis.webp",
    },
    {
        id: 2,
        username: "Ronaldo",
        profilePicture: "./assets/images/characters/Hera.webp",
    },
    {
        id: 3,
        username: "Neymar",
        profilePicture: "./assets/images/characters/Aphrodite.webp",
    },
    {
        id: 4,
        username: "Pele",
        profilePicture: "./assets/images/characters/Demeter.webp",
    },
    {
        id: 5,
        username: "Maradona",
        profilePicture: "./assets/images/characters/Apollo.webp",
    },
    {
        id: 6,
        username: "Zidane",
        profilePicture: "./assets/images/characters/Hermes.webp",
    },
];

export const FRIEND_REQUESTS: TempUser[] = [
    {
        id: 0,
        username: "Anthony",
        profilePicture: "./assets/images/characters/Zeus.webp",
    },
    {
        id: 100,
        username: "Lukaku",
        profilePicture: "./assets/images/characters/Athena.webp",
    },
    {
        id: 101,
        username: "Onana",
        profilePicture: "./assets/images/characters/Poseidon.webp",
    },
];

export const ALL_USERS: TempUser[] = [
    {
        id: 4,
        username: "Haaland",
        profilePicture: "./assets/images/characters/Artemis.webp",
    },
    {
        id: 5,
        username: "Mbappe",
        profilePicture: "./assets/images/characters/Hera.webp",
    },
    {
        id: 6,
        username: "Lamine Yamal",
        profilePicture: "./assets/images/characters/Aphrodite.webp",
    },
    {
        id: 7,
        username: "Dembele",
        profilePicture: "./assets/images/characters/Zeus.webp",
    },
    {
        id: 8,
        username: "Raphinha",
        profilePicture: "./assets/images/characters/Poseidon.webp",
    },
    {
        id: 9,
        username: "Vinicius",
        profilePicture: "./assets/images/characters/Apollo.webp",
    },
    {
        id: 10,
        username: "Pedri",
        profilePicture: "./assets/images/characters/Hestia.webp",
    },
    {
        id: 11,
        username: "Ibrahimovic",
        profilePicture: "./assets/images/characters/Hephaestus.webp",
    },
    {
        id: 12,
        username: "Gyokeres",
        profilePicture: "./assets/images/characters/Demeter.webp",
    },
];

export const SIDEBAR_CHANNELS: Channel[] = [
    // { id: 1, name: "General", isRemovable: false },
    // { id: 2, name: "Canal 1", isRemovable: true },
    // { id: 3, name: "Canal 2", isRemovable: true },
    // { id: 4, name: "Canal 3", isRemovable: true },
    // { id: 5, name: "Canal 4", isRemovable: true },
];

export const ALL_CHANNELS: Channel[] = [
    { id: 6, name: "Canal 5", isRemovable: true },
    { id: 7, name: "Canal 6", isRemovable: true },
    { id: 8, name: "Canal 7", isRemovable: true },
    { id: 9, name: "Canal 8", isRemovable: true },
    { id: 10, name: "Canal 9", isRemovable: true },
    { id: 11, name: "Canal 10", isRemovable: true },
    { id: 12, name: "Canal 11", isRemovable: true },
    { id: 13, name: "Canal 12", isRemovable: true },
    { id: 14, name: "Canal 13", isRemovable: true },
    { id: 15, name: "Canal 14", isRemovable: true },
];
