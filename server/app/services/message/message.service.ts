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
                    client.emit(ServerToClientEvent.ErrorMessage, 'roomId manquant pour un message privé');
                    return;
                }

                const hasAccess = await this.privateRoomService.hasAccess(message.roomId, authenticatedUserId);
                if (!hasAccess) {
                    client.emit(ServerToClientEvent.ErrorMessage, 'Accès refusé à ce canal privé');
                    return;
                }

                processedMessage = {
                    ...message,
                    roomId: message.roomId,
                    username: authenticatedUsername,
                    senderUid: authenticatedUserId,
                    timestamp: serverTimestamp,
                };
                await this.privateRoomService.updateLastActivity(message.roomId);
                break;
            }

            case MessageType.ROOM: {
                const room = this.roomService.getRoom(client);

                if (!room || room.roomId !== message.roomId) {
                    client.emit(ServerToClientEvent.ErrorMessage, 'Impossible d’envoyer un message dans cette salle');
                    return;
                }

                processedMessage = {
                    ...message,
                    roomId: room.roomId,
                    username: authenticatedUsername,
                    senderUid: authenticatedUserId,
                    timestamp: serverTimestamp,
                };

                break;
            }

            default:
                throw new Error(`Type de message non supporté: ${message.type}`);
        }

        await this.saveMessage(client, server, processedMessage);
    }


    async saveMessage(client: Socket, server: Server, message: IMessage) {

        try {
            const savedMessage = await this.chatService.saveMessage(message);

            const normalized = {
                message: savedMessage.message,
                username: savedMessage.username,
                senderUid: savedMessage.senderUid,
                timestamp: savedMessage.timestamp,
                roomId: message.roomId,
                type: message.type,
            };

            switch (message.type) {
                case MessageType.GLOBAL: {
                    const senderUid = normalized.senderUid!;
                    for (const [_, socket] of server.sockets.sockets) {
                        const uid = socket.data?.userId;
                        if (!uid) continue;
                        const blocked = await this.privateRoomService.isBlockedBetween(senderUid, uid);
                        if (!blocked) {
                            socket.emit(ServerToClientEvent.MessageReceived, normalized);
                        }
                    }
                    break;
                }

                case MessageType.PRIVATE: { 
                    const senderUid = normalized.senderUid!;
                    const members = await this.privateRoomService.getRoomMembers(normalized.roomId!);

                    for (const [_, socket] of server.sockets.sockets) {
                        if (socket.data?.userId === senderUid) {
                            socket.emit(ServerToClientEvent.MessageReceived, normalized);
                            break;
                        }
                    }

                    for (const member of members) {
                        if (member.uid === senderUid) continue;
                            console.log('\n[PRIVATE MESSAGE] Checking block state between:', { senderUid, receiverUid: member.uid });
                            const blockedA = await this.privateRoomService.isBlockedBetween(senderUid, member.uid);
                            const blockedB = await this.privateRoomService.isBlockedBetween(member.uid, senderUid);
                            console.log('[PRIVATE MESSAGE] Block check results:', {
                                    senderUid,
                                    receiverUid: member.uid,
                                    blockedA,
                                    blockedB,
                                    final: blockedA || blockedB
                                });
                            if (blockedA || blockedB){
                                console.warn(`[PRIVATE MESSAGE] Block detected between ${senderUid} and ${member.uid} → skipping message`);
                                continue;
                            }

                        for (const [_, socket] of server.sockets.sockets) {
                            if (socket.data?.userId === member.uid) {
                                socket.emit(ServerToClientEvent.MessageReceived, normalized);
                            }
                        }
                    }
                    break;
                }
                case MessageType.ROOM: {
                    const senderUid = normalized.senderUid!;

                    const socketsInRoom = await server.in(normalized.roomId!).fetchSockets();

                    for (const socket of socketsInRoom) {
                        const targetUid = socket.data?.userId;
                        if (!targetUid) continue;

                        const blocked = await this.privateRoomService.isBlockedBetween(senderUid, targetUid);
                        if (!blocked) {
                            socket.emit(ServerToClientEvent.MessageReceived, normalized);
                        }
                    }
                    break;
                }

                default:
                    throw new Error(`Type de message non supporté: ${message.type}`);
            }
        } catch (error) {
            client.emit(
                ServerToClientEvent.ErrorMessage,
                `Échec de l’envoi du message ${message.type}: ${error.message}`,
            );
        }
    }
}