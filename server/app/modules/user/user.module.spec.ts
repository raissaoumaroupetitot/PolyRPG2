// import { User, userSchema } from '@app/model/schema/user.schema';
// import { UserService } from '@app/services/user/user.service';
// import { Logger } from '@nestjs/common';
// import { MongooseModule } from '@nestjs/mongoose';
// import { Test, TestingModule } from '@nestjs/testing';
// import { MongoMemoryServer } from 'mongodb-memory-server';
// import { UserModule } from './user.module';

// describe('UserModule', () => {
//     let module: TestingModule;
//     let userService: UserService;
//     let mongoServer: MongoMemoryServer;

//     beforeAll(async () => {
//         mongoServer = await MongoMemoryServer.create();

//         module = await Test.createTestingModule({
//             imports: [
//                 MongooseModule.forRootAsync({
//                     useFactory: async () => ({
//                         uri: mongoServer.getUri(),
//                     }),
//                 }),
//                 MongooseModule.forFeature([{ name: User.name, schema: userSchema }]),
//                 UserModule,
//             ],
//             providers: [UserService, Logger],
//         }).compile();

//         userService = module.get<UserService>(UserService);
//     });

//     afterAll(async () => {
//         await module.close();
//         await mongoServer.stop();
//     });

//     it('should be defined', () => {
//         expect(module).toBeDefined();
//         expect(userService).toBeDefined();
//     });
// });
