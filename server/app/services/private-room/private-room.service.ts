import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model } from 'mongoose';
import { PrivateRoom, PrivateRoomRole, PrivateRoomMember } from '@app/model/schema/private-room.schema';
import { Server } from 'socket.io';

export interface CreatePrivateRoomDto {
    name: string;
    ownerId: string;
    ownerUsername: string;
}

export interface InviteMemberDto {
    roomId: string;
    userId: string;
    username: string;
    invitedBy: string;
}

@Injectable()
export class PrivateRoomService {
    constructor(
        @InjectModel(PrivateRoom.name) private privateRoomModel: Model<PrivateRoom>
    ) {}

    async createPrivateRoom(createRoomDto: CreatePrivateRoomDto): Promise<PrivateRoom> {
        const roomId = this.generateRoomId();
        
        const owner: PrivateRoomMember = {
            userId: createRoomDto.ownerId,
            username: createRoomDto.ownerUsername,
            role: PrivateRoomRole.OWNER,
            joinedAt: new Date()
        };

        const privateRoom = new this.privateRoomModel({
            roomId,
            name: createRoomDto.name,
            ownerId: createRoomDto.ownerId,
            members: [owner],
            isActive: true,
            lastActivity: new Date()
        });

        return privateRoom.save();
    }

    async inviteMember(inviteDto: InviteMemberDto): Promise<PrivateRoom | null> {
        const room = await this.privateRoomModel.findOne({ 
            roomId: inviteDto.roomId,
            isActive: true 
        });

        if (!room) {
            throw new Error('Salle introuvable');
        }

        if (room.ownerId !== inviteDto.invitedBy) {
            throw new Error('Seul le propriétaire peut inviter des membres');
        }

        const existingMember = room.members.find(m => m.userId === inviteDto.userId);
        if (existingMember) {
            throw new Error('Ce membre est déjà dans la salle');
        }

        const newMember: PrivateRoomMember = {
            userId: inviteDto.userId,
            username: inviteDto.username,
            role: PrivateRoomRole.MEMBER,
            joinedAt: new Date()
        };

        room.members.push(newMember);
        room.lastActivity = new Date();

        return room.save();
    }

    async removeMember(roomId: string, userIdToRemove: string, removedBy: string): Promise<PrivateRoom | null> {
        const room = await this.privateRoomModel.findOne({ 
            roomId,
            isActive: true 
        });

        if (!room) {
            throw new Error('Salle introuvable');
        }

        if (room.ownerId !== removedBy) {
            throw new Error('Seul le propriétaire peut retirer des membres');
        }

        if (userIdToRemove === room.ownerId) {
            throw new Error('Le propriétaire ne peut pas se retirer de sa propre salle');
        }

        room.members = room.members.filter(m => m.userId !== userIdToRemove);
        room.lastActivity = new Date();

        return room.save();
    }

    async getUserRooms(userId: string): Promise<PrivateRoom[]> {
        return this.privateRoomModel.find({
            'members.userId': userId,
            isActive: true
        }).sort({ lastActivity: -1 });
    }

    async getRoom(roomId: string): Promise<PrivateRoom | null> {
        return this.privateRoomModel.findOne({ 
            roomId,
            isActive: true 
        });
    }

    async hasAccess(roomId: string, userId: string): Promise<boolean> {
        const room = await this.privateRoomModel.findOne({
            roomId,
            'members.userId': userId,
            isActive: true
        });
        return !!room;
    }

    async deleteRoom(roomId: string, userId: string): Promise<boolean> {
        const room = await this.privateRoomModel.findOne({ 
            roomId,
            isActive: true 
        });

        if (!room) {
            throw new Error('Salle introuvable');
        }

        if (room.ownerId !== userId) {
            throw new Error('Seul le propriétaire peut supprimer la salle');
        }

        room.isActive = false;
        await room.save();
        return true;
    }

    async updateLastActivity(roomId: string): Promise<void> {
        await this.privateRoomModel.updateOne(
            { roomId, isActive: true },
            { lastActivity: new Date() }
        );
    }

    async notifyRoomMembers(server: Server, roomId: string, event: string, data: any, excludeUserId?: string): Promise<void> {
        const room = await this.getRoom(roomId);
        if (!room) return;

        room.members.forEach(member => {
            if (excludeUserId && member.userId === excludeUserId) return;
            
            server.emit(`user:${member.userId}:${event}`, data);
        });
    }

    private generateRoomId(): string {
        return `private_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    }
}