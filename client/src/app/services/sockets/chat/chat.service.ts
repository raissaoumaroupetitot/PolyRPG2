import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { MAX_GENERATION_VALUE } from '@app/constants';
import { ILogMessage } from '@app/interfaces/backend-interfaces/log.interface';
import { IMessage } from '@app/interfaces/backend-interfaces/message.interface';
import { ChatMessage } from '@app/interfaces/chat-message';
import { LogMessage } from '@app/interfaces/log-message';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';
import { MessageType } from '@common/interfaces/message-type';
import { map, Observable } from 'rxjs';
import { environment } from 'src/environments/environment';
import { Subject } from 'rxjs';

@Injectable({
    providedIn: 'root',
})
export class ChatService {
    private chatsUrl = `${environment.serverUrl}/chat`;
    private messagesSubject = new Subject<ChatMessage>();
    public messages$ = this.messagesSubject.asObservable();
    constructor(
        private socketCommunication: SocketCommunicationService,
        private http: HttpClient,
    ) {}

    sendMessage(content: string, type: MessageType, roomId?: string) {

        if (roomId?.startsWith("private_") && type === MessageType.ROOM) {
            console.warn("[PATCH] Fixing message type from ROOM to PRIVATE (frontend)");
            type = MessageType.PRIVATE;
        }

        console.log('ChatService.sendMessage called, raw type:', type, 'roomId:', roomId);
        console.trace('sendMessage called from:');

        const message: IMessage = {
            message: content,
            type,
            ...(type !== MessageType.GLOBAL && roomId ? { roomId } : {})
        };

        console.log('Sending message:', message);

        this.socketCommunication.send(ClientToServerEvent.SendMessage, message);
    }

    onMessageReceived(callback: (message: ChatMessage, type: MessageType) => void) {
        this.socketCommunication.on<IMessage>(ServerToClientEvent.MessageReceived, (backendMessage) => {
            if (backendMessage.roomId?.startsWith("private_") && backendMessage.type === MessageType.ROOM) {
                console.warn("[PATCH FRONT] Transforming ROOM → PRIVATE on received message");
                backendMessage.type = MessageType.PRIVATE;
            }
            const formattedMessage: ChatMessage = {
                id: this.generateUniqueId(),
                username: backendMessage.username || 'Inconnu',
                message: backendMessage.message,
                timestamp: backendMessage.timestamp || new Date(),
                senderUid: backendMessage.senderUid || 'Inconnu',
                roomId: backendMessage.roomId ?? undefined,
            };
            callback(formattedMessage, backendMessage.type);
        });
    }

    onLogReceived(callback: (message: LogMessage) => void) {
        this.socketCommunication.on<ILogMessage>(ServerToClientEvent.LogReceived, (backendMessage) => {
            const formattedMessage: LogMessage = {
                id: this.generateUniqueId(),
                message: backendMessage.message,
                timestamp: backendMessage.timestamp,
                players: backendMessage.players,
            };
            callback(formattedMessage);
        });
    }

    generateUniqueId(): number {
        return Math.floor(Math.random() * MAX_GENERATION_VALUE);
    }

    getMessagesByType(type: MessageType, roomCode?: string): Observable<ChatMessage[]> {
        let params = new HttpParams().set('type', type);
        if (roomCode && (type === MessageType.ROOM || type === MessageType.PRIVATE)) {
            params = params.set('roomCode', roomCode);
        }
        
        return this.http.get<ChatMessage[]>(this.chatsUrl, { params }).pipe(
            map((messages: ChatMessage[]) =>
                messages.map((backendMessage) => ({
                id: this.generateUniqueId(),
                username: backendMessage.username,
                message: backendMessage.message,
                timestamp: backendMessage.timestamp,
                senderUid: backendMessage.senderUid || 'Inconnu',
                roomId: (backendMessage as any).roomId ?? undefined,
                type: type                       
            }))
            ),
        );
    }

   getMessagesByRoom(roomCode: string): Observable<ChatMessage[]> {
        return this.getMessagesByType(MessageType.ROOM, roomCode);
    }

    getGlobalMessages(): Observable<ChatMessage[]> {
        return this.getMessagesByType(MessageType.GLOBAL);
    }
}
