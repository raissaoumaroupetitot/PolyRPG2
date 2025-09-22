import { UserController } from '@app/controllers/user/user.controller';
import { UserService } from '@app/services/user/user.service';
import { Module } from '@nestjs/common';
import { FirebaseAdminModule } from '../firebase-admin/firebase-admin.module';

@Module({
    imports: [FirebaseAdminModule],
    controllers: [UserController],
    providers: [UserService],
    exports: [UserService],
})
export class UserModule {}
