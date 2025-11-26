import { Injectable } from '@angular/core';
import { BehaviorSubject } from 'rxjs';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { ServerToClientEvent } from '@common/socket.events';

@Injectable({ providedIn: 'root' })
export class RoomPresenceService {

  private currentRoomIdSubject = new BehaviorSubject<string | null>(null);
  currentRoomId$ = this.currentRoomIdSubject.asObservable();

  constructor(private socketService: SocketCommunicationService) {
    this.registerSocketEvents();
  }

  private registerSocketEvents() {
    this.socketService.on<{ roomId: string }>(
        ServerToClientEvent.EnterWaitingRoom,
        (data) => {
            this.currentRoomIdSubject.next(data.roomId);
        }
    );

    this.socketService.on(ServerToClientEvent.ExitWaitingRoom, () => {
        this.currentRoomIdSubject.next(null);
    });
  }

  getCurrentRoomId(): string | null {
    return this.currentRoomIdSubject.value;
  }
}
