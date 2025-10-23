import { ChatModule } from '@app/modules/chat/chat.module';
import { RoomService } from '@app/services/room/room.service';
import { UserService } from '@app/services/user/user.service';
import { Module } from '@nestjs/common';

@Module({
  imports: [ChatModule],
  providers: [RoomService, UserService],
  exports: [RoomService],
})
export class RoomModule {}
