import { Controller, Get, Logger } from '@nestjs/common';
import { RoomService } from '@app/services/room/room.service';

@Controller('waiting-rooms')
export class WaitingRoomsController {
  private readonly logger = new Logger(WaitingRoomsController.name);

  constructor(private readonly roomService: RoomService) {}

  @Get()
  getWaitingRooms() {
    this.logger.log('ASK waiting-rooms: fetching current waiting rooms list');
    const rooms = this.roomService.getWaitingRooms();
    this.logger.log(`ASK waiting-rooms: ${rooms.length} room(s) returned`);
    return rooms;
  }
}