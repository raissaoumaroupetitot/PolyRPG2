// src/app/services/avatars-purchase/avatars-purchase.service.ts
import { Injectable, signal } from "@angular/core";
import { HttpClient, HttpHeaders } from "@angular/common/http";
import { firstValueFrom } from "rxjs";
import { environment } from "src/environments/environment";
import { FireAuthService } from "../fire-auth/fire-auth.service";
import { Avatar } from "@common/interfaces/player";
import { DEFAULT_AVATARS } from "@common/avatars-info";

export interface AvatarPurchaseResponse {
    message: string;
    newBalance: number;
    ownedPurchasableAvatars: string[];
}

@Injectable({
    providedIn: "root",
})
export class AvatarsPurchaseService {
    private readonly baseUrl = `${environment.serverUrl}/user`;

    ownedPurchasableAvatars = signal<string[]>([]);
    availableAvatars = signal<Avatar[]>([]);
    avatars: Avatar[] = [];
    balance = signal<number>(0);

    constructor(
        private http: HttpClient,
        private authService: FireAuthService
    ) {
        console.log(
            "AvatarsPurchaseService initialized with baseUrl:",
            this.baseUrl
        );
    }

    private async getAuthHeaders(): Promise<HttpHeaders> {
        const token = await this.authService.getToken();
        console.log("Token exists:", !!token);
        return new HttpHeaders({
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
        });
    }

    // GET /user/avatars/owned
    async getOwnedAvatars(): Promise<string[]> {
        try {
            console.log(
                "Fetching owned avatars from:",
                `${this.baseUrl}/avatars/owned`
            );
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ ownedPurchasableAvatars: string[] }>(
                    `${this.baseUrl}/avatars/owned`,
                    { headers }
                )
            );
            console.log("Owned avatars response:", response);
            this.ownedPurchasableAvatars.set(response.ownedPurchasableAvatars);
            return response.ownedPurchasableAvatars;
        } catch (error) {
            console.error("Failed to get owned avatars:", error);
            throw error;
        }
    }

    // POST /user/avatars/purchase
    async purchaseAvatar(
        avatarURL: string,
        price: number
    ): Promise<AvatarPurchaseResponse> {
        try {
            console.log("Purchasing avatar:", { avatarURL, price });
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.post<AvatarPurchaseResponse>(
                    `${this.baseUrl}/avatars/purchase`,
                    { avatarURL, price },
                    { headers }
                )
            );

            console.log("Purchase response:", response);
            this.ownedPurchasableAvatars.set(response.ownedPurchasableAvatars);
            this.balance.set(response.newBalance);

            return response;
        } catch (error) {
            console.error("Failed to purchase avatar:", error);
            throw error;
        }
    }

    // GET /user/avatars/available
    async getAvailableAvatars(): Promise<Avatar[]> {
        try {
            console.log(
                "Fetching available avatars from:",
                `${this.baseUrl}/avatars/available`
            );
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ availableAvatars: Avatar[] }>(
                    `${this.baseUrl}/avatars/available`,
                    { headers }
                )
            );
            console.log("Available avatars response:", response);
            console.log(
                "Number of avatars:",
                response.availableAvatars?.length
            );

            if (
                !response.availableAvatars ||
                response.availableAvatars.length === 0
            ) {
                console.warn("No avatars returned from server!");
            }

            this.availableAvatars.set(response.availableAvatars || []);
            console.log(
                "Signal updated. Current value:",
                this.availableAvatars()
            );
            return response.availableAvatars || [];
        } catch (error) {
            console.error("Failed to get available avatars:", error);
            console.error("Error details:", error);
            throw error;
        }
    }

    // GET /user/balance
    async getBalance(): Promise<number> {
        try {
            console.log("Fetching balance from:", `${this.baseUrl}/balance`);
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ balance: number }>(`${this.baseUrl}/balance`, {
                    headers,
                })
            );
            console.log("Balance response:", response);
            this.balance.set(response.balance);
            return response.balance;
        } catch (error) {
            console.error("Failed to get balance:", error);
            throw error;
        }
    }

    async loadAvatars(): Promise<Avatar[]> {
        try {
            const ownedAvatarURLs = (await this.getOwnedAvatars()) ?? [];

            // If user owns no purchasable avatars, only show defaults
            if (ownedAvatarURLs.length === 0) {
                this.avatars = DEFAULT_AVATARS;
                console.log('User owns no purchasable avatars — loading defaults only.');
                return this.avatars;
            }

            const availableAvatars = await this.getAvailableAvatars();

            // Only include avatars the user actually owns
            const ownedPurchasableAvatars = availableAvatars.filter((avatar: Avatar) =>
                ownedAvatarURLs.includes(avatar.src)
            );

            this.avatars = [...DEFAULT_AVATARS, ...ownedPurchasableAvatars];
            console.log('Loaded avatars:', this.avatars.length);

            return this.avatars;
        } catch (error) {
            console.error('Failed to load avatars:', error);
            this.avatars = DEFAULT_AVATARS;
            return this.avatars;
        }
    }

}