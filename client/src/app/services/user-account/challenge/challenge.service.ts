import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import { environment } from 'src/environments/environment';
import { FireAuthService } from '../fire-auth/fire-auth.service';

interface IncrementChallengeResponse {
  message: string;
}

@Injectable({
  providedIn: 'root'
})
export class ChallengeService {
  private readonly baseUrl = `${environment.serverUrl}/statistics`;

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

  // POST /statistics/challenges/increment
  async incrementChallengesCompleted(): Promise<IncrementChallengeResponse> {
    try {
      const headers = await this.getAuthHeaders();
      const response = await firstValueFrom(
        this.http.post<IncrementChallengeResponse>(
          `${this.baseUrl}/challenges/increment`,
          {},
          { headers }
        )
      );
      console.log('Challenge completion incremented successfully');
      return response;
    } catch (error) {
      console.error('Failed to increment challenges completed:', error);
      throw error;
    }
  }
}