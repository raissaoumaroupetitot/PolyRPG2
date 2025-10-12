import { UserController } from '@app/controllers/user/user.controller';
import { UserService } from '@app/services/user/user.service';
import { Module } from '@nestjs/common';
import { FirebaseAdminModule } from '../firebase-admin/firebase-admin.module';
import { LoggerModule } from '@app/modules/logger/logger.module';

@Module({
    imports: [FirebaseAdminModule,LoggerModule],
    controllers: [UserController],
    providers: [UserService],
    exports: [UserService],
})
export class UserModule {}
