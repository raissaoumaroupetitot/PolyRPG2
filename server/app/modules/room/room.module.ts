import { ChatModule } from '@app/modules/chat/chat.module';
import { RoomService } from '@app/services/room/room.service';
import { Module } from '@nestjs/common';
import { UserModule } from '../user/user.module';

@Module({
    imports: [ChatModule, UserModule],
    providers: [RoomService],
    exports: [RoomService],
})
export class RoomModule {}
