import { IMessage } from '@app/interfaces/message.interface';
import { ChatService } from '@app/services/chat/chat.service';
import { RoomService } from '@app/services/room/room.service';
import { ServerToClientEvent } from '@common/socket.events';
import { MessageType } from '@common/interfaces/message-type';
import { Injectable } from '@nestjs/common';
import { Server, Socket } from 'socket.io';

@Injectable()
export class MessageService {
    constructor(
        private chatService: ChatService,
        private roomService: RoomService,
    ) {}

    async onMessageReceived(client: Socket, server: Server, message: IMessage) {
        let processedMessage: IMessage;

        switch (message.type) {
            case MessageType.ROOM:
                const roomId = this.roomService.getRoomId(client);
                processedMessage = {
                    ...message,
                    roomId,
                    username: client.data.username || 'Joueur',
                };
                break;

            case MessageType.GLOBAL:
                processedMessage = {
                    ...message,
                    roomId: 'global',
                    username: client.data.username || 'Joueur Anonyme',
                };
                break;

            /*case MessageType.PRIVATE:
                // Pour les messages privés, on garde le roomId tel quel (sera l'ID du destinataire)
                processedMessage = {
                    ...message,
                    username: client.data.username || 'Joueur',
                };
                break;*/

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

                /*case MessageType.PRIVATE:
                    // Envoyer au destinataire et à l'expéditeur
                    server.to(message.roomId).emit(ServerToClientEvent.MessageReceived, savedMessage);
                    client.emit(ServerToClientEvent.MessageReceived, savedMessage);
                    break;*/
            }
        } catch (error) {
            client.emit(ServerToClientEvent.ErrorMessage, `Failed to send ${message.type} message.`);
        }
    }
}
