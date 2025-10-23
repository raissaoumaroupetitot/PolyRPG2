import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../../environments/environment';

export interface WaitingRoom {
  roomId: string;
  gameName: string;
  gameImage: string;
  gameDescription: string;
  gameMode: string;
  gameDimension: number;
  playerCount: number;
  maxPlayers: number;
  gameAvailability: string;
  entryFee: number;
  dropInEnabled: boolean;
  adminId: string;
}

@Injectable({
  providedIn: 'root'
})
export class WaitingRoomsService {
  private readonly apiUrl = `${environment.serverUrl}/waiting-rooms`;

  constructor(private http: HttpClient) {}

  getWaitingRooms(): Observable<WaitingRoom[]> {
    return this.http.get<WaitingRoom[]>(this.apiUrl);
  }
}