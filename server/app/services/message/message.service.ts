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
                    senderUid: authenticatedUserId,
                    timestamp: serverTimestamp,
                };
                break;

            case MessageType.PRIVATE: {
                if (!message.roomId) {
                    throw new Error('roomId manquant pour un message privé');
                }

                const hasAccess = await this.privateRoomService.hasAccess(message.roomId, authenticatedUserId);
                if (!hasAccess) {
                    client.emit(ServerToClientEvent.ErrorMessage, 'Accès refusé à ce canal privé');
                    return;
                }

                const members = await this.privateRoomService.getRoomMembers(message.roomId);
                const sender = await this.privateRoomService.getUserByUid(authenticatedUserId);
                if (!sender) return;

                for (const member of members) {
                    if (member.uid === authenticatedUserId) continue;

                    const receiver = await this.privateRoomService.getUserByUid(member.uid);
                    if (!receiver) continue;

                    const blockedByReceiver = receiver.blockedUsers?.includes(authenticatedUserId);
                    const blockedBySender = sender.blockedUsers?.includes(receiver.uid);

                    if (blockedByReceiver || blockedBySender) {
                        client.emit(ServerToClientEvent.ErrorMessage, `Message non envoyé : blocage actif entre vous et ${receiver.username}`);
                        return; 
                    }
                }

                processedMessage = {
                    ...message,
                    username: authenticatedUsername,
                    senderUid: authenticatedUserId,
                    timestamp: serverTimestamp,
                };

                await this.privateRoomService.updateLastActivity(message.roomId);
                break;
            }

            case MessageType.ROOM:
                processedMessage = {
                    ...message,
                    roomId: message.roomId,
                    username: authenticatedUsername,
                    senderUid: authenticatedUserId,
                    timestamp: serverTimestamp,
                };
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

                case MessageType.PRIVATE:
                case MessageType.ROOM: {
                    const senderUid = message.senderUid;

                    if (!senderUid) {
                        console.warn('Message sans senderUid détecté (ancien message)');
                        server.to(message.roomId).emit(ServerToClientEvent.MessageReceived, savedMessage);
                        return;
                    }

                    const members = await this.privateRoomService.getRoomMembers(message.roomId);
                    const sender = await this.privateRoomService.getUserByUid(senderUid);
                    if (!sender) {
                        console.error('Sender non trouvé pour filtrage blocage');
                        return;
                    }

                    for (const member of members) {
                        if (member.uid === senderUid) continue; 

                        const receiver = await this.privateRoomService.getUserByUid(member.uid);
                        if (!receiver) continue;

                        const blockedByReceiver = receiver.blockedUsers?.includes(senderUid);
                        const blockedBySender = sender.blockedUsers?.includes(receiver.uid);
                        if (blockedByReceiver || blockedBySender) {
                            console.log(`Message ignoré (blocage entre ${sender.username} et ${receiver.username})`);
                            continue;
                        }

                        for (const [_, socket] of server.sockets.sockets) {
                            if (socket.data?.userId === receiver.uid) {
                                socket.emit(ServerToClientEvent.MessageReceived, {
                                    ...savedMessage,
                                    type: message.type,
                                    roomId: message.roomId,
                                });
                            }
                        }
                    }
                    break;
                }

                default:
                    console.warn(`Type de message non supporté: ${message.type}`);
                    break;
            }
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Échec de l’envoi du message ${message.type}: ${error.message}`,
            );
        }
    }


}