import { IMessage } from '@app/interfaces/message.interface';
import { ChatService } from '@app/services/chat/chat.service';
import { RoomService } from '@app/services/room/room.service';
import { PrivateRoomService } from '@app/services/private-room/private-room.service';
import { ServerToClientEvent } from '@common/socket.events';
import { MessageType } from '@common/interfaces/message-type';
import { Injectable } from '@nestjs/common';
import { Server, Socket } from 'socket.io';

@Injectable()
export class MessageService {
    constructor(
        private chatService: ChatService,
        private roomService: RoomService,
        private privateRoomService: PrivateRoomService,
    ) {}

    async onMessageReceived(client: Socket, server: Server, message: IMessage) {
        if (!client.data?.isAuthenticated) {
            client.emit(ServerToClientEvent.ErrorMessage, 'Non authentifié - connexion requise');
            return;
        }

        const authenticatedUsername = client.data.username;
        const authenticatedUserId = client.data.userId;
        if (!authenticatedUsername || !authenticatedUserId) {
            client.emit(ServerToClientEvent.ErrorMessage, 'Informations utilisateur manquantes');
            return;
        }

        const serverTimestamp = new Date();
        let processedMessage: IMessage;

        switch (message.type) {
            case MessageType.GLOBAL:
                processedMessage = {
                    ...message,
                    roomId: 'global',
                    username: authenticatedUsername,
                    timestamp: serverTimestamp,
                };
                break;

            case MessageType.ROOM:
            case MessageType.PRIVATE:
                if (!message.roomId) {
                    throw new Error('roomId manquant pour un message de canal');
                }

                const hasAccess = await this.privateRoomService.hasAccess(message.roomId, authenticatedUserId);
                if (!hasAccess) {
                    client.emit(ServerToClientEvent.ErrorMessage, 'Accès refusé à ce canal');
                    return;
                }

                processedMessage = {
                    ...message,
                    username: authenticatedUsername,
                    timestamp: serverTimestamp,
                };

                await this.privateRoomService.updateLastActivity(message.roomId);
                break;

            default:
                throw new Error(`Type de message non supporté: ${message.type}`);
        }

        await this.saveMessage(client, server, processedMessage);
    }

    async saveMessage(client: Socket, server: Server, message: IMessage) {
        try {
            const savedMessage = await this.chatService.saveMessage(message);

            switch (message.type) {
                case MessageType.GLOBAL:
                    server.emit(ServerToClientEvent.MessageReceived, savedMessage);
                    break;

                case MessageType.ROOM:
                case MessageType.PRIVATE:
                    server.to(`private:${message.roomId}`).emit(ServerToClientEvent.MessageReceived, {
                        ...savedMessage,
                        type: MessageType.ROOM,
                        roomId: message.roomId,
                    });
                    break;
            }
        } catch (error) {
            client.emit(ServerToClientEvent.ErrorMessage, `Échec de l’envoi du message ${message.type}`);
        }
    }
}