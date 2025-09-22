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

        let processedMessage: IMessage;

        switch (message.type) {
            case MessageType.ROOM:
                const roomId = this.roomService.getRoomId(client);
                processedMessage = {
                    ...message,
                    roomId,
                    username: authenticatedUsername,
                };
                break;

            case MessageType.GLOBAL:
                processedMessage = {
                    ...message,
                    roomId: 'global',
                    username: authenticatedUsername,
                };
                break;

            case MessageType.PRIVATE:
                const hasAccess = await this.privateRoomService.hasAccess(message.roomId!, authenticatedUserId);
                if (!hasAccess) {
                    throw new Error('Accès refusé à cette salle privée');
                }
                
                processedMessage = {
                    ...message,
                    username: authenticatedUsername, // Nom authentifié depuis Firebase
                };
                
                await this.privateRoomService.updateLastActivity(message.roomId!);
                break;

            default:
                throw new Error(`Type de message non supporté: ${message.type}`);
        }

        await this.saveMessage(client, server, processedMessage);
    }

    async saveMessage(client: Socket, server: Server, message: IMessage) {
        try {
            const savedMessage = await this.chatService.saveMessage(message);
            
            // Logique d'envoi selon le type de message
            switch (message.type) {
                case MessageType.ROOM:
                    // Envoyer à tous les clients de la room
                    server.to(message.roomId).emit(ServerToClientEvent.MessageReceived, savedMessage);
                    break;

                case MessageType.GLOBAL:
                    // Envoyer à tous les clients connectés
                    server.emit(ServerToClientEvent.MessageReceived, savedMessage);
                    break;

                case MessageType.PRIVATE:
                    server.to(`private:${message.roomId}`).emit(ServerToClientEvent.MessageReceived, savedMessage);
                    break;
            }
        } catch (error) {
            client.emit(ServerToClientEvent.ErrorMessage, `Failed to send ${message.type} message.`);
        }
    }
}
