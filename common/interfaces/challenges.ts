export interface Challenge {
    id: number;
    title: string;
    description: string;
    isAssigned: boolean;
    isSuccessful: boolean;
    reward: number;
}