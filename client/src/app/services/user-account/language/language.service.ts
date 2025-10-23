import { Injectable, signal } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { environment } from 'src/environments/environment';
import { FireAuthService } from '../fire-auth/fire-auth.service';

interface LanguageResponse {
  selectedLanguage: string;
}

interface SetLanguageResponse {
  message: string;
  selectedLanguage: string;
}

@Injectable({
  providedIn: 'root'
})
export class LanguageService {
  private readonly baseUrl = `${environment.serverUrl}/user`;

  selectedLanguage = signal<string>('en');

  constructor(
    private http: HttpClient,
    private authService: FireAuthService
  ) {}

  private async getAuthHeaders(): Promise<HttpHeaders> {
    const token = await this.authService.getToken();
    return new HttpHeaders({
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    });
  }

  // GET /user/language/selected
  async getSelectedLanguage(): Promise<string> {
    try {
      const headers = await this.getAuthHeaders();
      const response = await firstValueFrom(
        this.http.get<LanguageResponse>(
          `${this.baseUrl}/language/selected`,
          { headers }
        )
      );
      this.selectedLanguage.set(response.selectedLanguage);
      return response.selectedLanguage;
    } catch (error) {
      console.error('Failed to get selected language:', error);
      throw error;
    }
  }

  // POST /user/language/select
  async setSelectedLanguage(language: string): Promise<SetLanguageResponse> {
    try {
      const headers = await this.getAuthHeaders();
      const response = await firstValueFrom(
        this.http.post<SetLanguageResponse>(
          `${this.baseUrl}/language/select`,
          { language },
          { headers }
        )
      );
      this.selectedLanguage.set(response.selectedLanguage);
      return response;
    } catch (error) {
      console.error('Failed to set selected language:', error);
      throw error;
    }
  }
}