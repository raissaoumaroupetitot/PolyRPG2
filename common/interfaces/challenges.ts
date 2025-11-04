export interface Challenge {
    id: number;
    title: string;
    description: string;
    isAssigned: boolean;
    isSuccessful: boolean;
    goal: number;
    reward: number;
}