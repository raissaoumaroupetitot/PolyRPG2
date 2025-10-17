// src/app/services/theme/theme.service.ts
import { Injectable, signal } from "@angular/core";
import { HttpClient, HttpHeaders } from "@angular/common/http";
import { firstValueFrom } from "rxjs";
import { environment } from "src/environments/environment";
import { FireAuthService } from "../fire-auth/fire-auth.service";
import { Theme } from '@common/interfaces/theme';

export interface ThemeOption {
    theme: string;
    price: number;
    title: string;
    owned: boolean;
}

export interface PurchaseThemeResponse {
    message: string;
    newBalance: number;
    ownedThemes: string[];
}

@Injectable({
    providedIn: "root",
})
export class ThemeService {
    private readonly baseUrl = `${environment.serverUrl}/user`;

    ownedThemes = signal<string[]>([Theme.Gold]);
    selectedTheme = signal<string>(Theme.Gold);
    availableThemes = signal<ThemeOption[]>([]);
    balance = signal<number>(0);

    constructor(
        private http: HttpClient,
        private authService: FireAuthService
    ) {}

    private async getAuthHeaders(): Promise<HttpHeaders> {
        const token = await this.authService.getToken();
        return new HttpHeaders({
            Authorization: `Bearer ${token}`,
            "Content-Type": "application/json",
        });
    }

    // GET /user/themes/owned
    async getOwnedThemes(): Promise<string[]> {
        try {
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ ownedThemes: string[] }>(
                    `${this.baseUrl}/themes/owned`,
                    { headers }
                )
            );
            this.ownedThemes.set(response.ownedThemes);
            return response.ownedThemes;
        } catch (error) {
            console.error("Failed to get owned themes:", error);
            throw error;
        }
    }

    // GET /user/themes/selected
    async getSelectedTheme(): Promise<string> {
        try {
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ selectedTheme: string }>(
                    `${this.baseUrl}/themes/selected`,
                    { headers }
                )
            );
            this.selectedTheme.set(response.selectedTheme);
            return response.selectedTheme;
        } catch (error) {
            console.error("Failed to get selected theme:", error);
            throw error;
        }
    }

    // POST /user/themes/select
    async selectTheme(theme: string): Promise<void> {
        try {
            const headers = await this.getAuthHeaders();
            await firstValueFrom(
                this.http.post<{ message: string; selectedTheme: string }>(
                    `${this.baseUrl}/themes/select`,
                    { theme },
                    { headers }
                )
            );
            this.selectedTheme.set(theme);
        } catch (error) {
            console.error("Failed to select theme:", error);
            throw error;
        }
    }

    // POST /user/themes/purchase
    async purchaseTheme(
        theme: string,
        price: number
    ): Promise<PurchaseThemeResponse> {
        try {
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.post<PurchaseThemeResponse>(
                    `${this.baseUrl}/themes/purchase`,
                    { theme, price },
                    { headers }
                )
            );

            this.ownedThemes.set(response.ownedThemes);
            this.balance.set(response.newBalance);

            return response;
        } catch (error) {
            console.error("Failed to purchase theme:", error);
            throw error;
        }
    }

    // GET /user/themes/available
    async getAvailableThemes(): Promise<ThemeOption[]> {
        try {
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ availableThemes: ThemeOption[] }>(
                    `${this.baseUrl}/themes/available`,
                    { headers }
                )
            );

            if (
                !response.availableThemes ||
                response.availableThemes.length === 0
            ) {
                console.warn("No themes returned from server!");
            }

            this.availableThemes.set(response.availableThemes || []);

            return response.availableThemes || [];
        } catch (error) {
            console.error("Failed to get available themes:", error);
            console.error("Error details:", error);
            throw error;
        }
    }

    // GET /user/balance
    async getBalance(): Promise<number> {
        try {
            const headers = await this.getAuthHeaders();
            const response = await firstValueFrom(
                this.http.get<{ balance: number }>(`${this.baseUrl}/balance`, {
                    headers,
                })
            );
            this.balance.set(response.balance);
            return response.balance;
        } catch (error) {
            console.error("Failed to get balance:", error);
            throw error;
        }
    }
}