// import { Component } from '@angular/core';
// import { HeaderComponent } from '@app/components/header/header.component';
// import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
// import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';
// import { UserAccount } from '@common/interfaces/user-account';
// import { UserStatistics } from '@common/interfaces/user-statistics';
// import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';

// @Component({
//   selector: 'app-leaderboards-page',
//   standalone: true,
//   imports: [HeaderComponent],
//   templateUrl: './leaderboards-page.component.html',
//   styleUrl: './leaderboards-page.component.scss'
// })
// export class LeaderboardsPageComponent {
//   constructor(private userService: UserAccountService, private socketService: SocketCommunicationService){}
//   users: UserAccount[] = this.userService.allUsers

//     async ngOnInit() {
//       await this.socketService.connect();
//       this.socketService.send(ClientToServerEvent.GetUserStatistics);
  
//       this.socketService.on<UserStatistics>(
//         ServerToClientEvent.UserStatistics,
//         (statistics: UserStatistics) => {
//           console.log(statistics);
//           this.userStats = {
//             uid: statistics.uid,
//             numOfClassicPartiesPlayed: statistics.numOfClassicPartiesPlayed,
//             numOfCTFPartiesPlayed: statistics.numOfCTFPartiesPlayed,
//             numOfPartiesWon: statistics.numOfPartiesWon,
//             gameDurationsForPlayer: statistics.gameDurationsForPlayer,
//           };
//         }
//       );
//     }
// }



import { Component } from '@angular/core';
import { HeaderComponent } from '@app/components/header/header.component';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';
import { UserAccount } from '@common/interfaces/user-account';
import { UserStatistics } from '@common/interfaces/user-statistics';
import { ClientToServerEvent, ServerToClientEvent } from '@common/socket.events';
import { DecimalPipe } from '@angular/common';

interface LeaderboardUser extends UserAccount {
  statistics?: UserStatistics;
  totalGamesPlayed?: number;
  winRate?: number;
  totalGameDuration?: number;
}

@Component({
  selector: 'app-leaderboards-page',
  standalone: true,
  imports: [HeaderComponent, DecimalPipe],
  templateUrl: './leaderboards-page.component.html',
  styleUrl: './leaderboards-page.component.scss'
})
export class LeaderboardsPageComponent {
  users: LeaderboardUser[] = [];
  isLoading: boolean = false;

  constructor(
    private userService: UserAccountService, 
    private socketService: SocketCommunicationService
  ) {}

  async ngOnInit() {
    await this.socketService.connect();
    
    // Get all users from the service
    this.users = [...this.userService.allUsers];
    
    // Request all users' statistics
    this.socketService.send(ClientToServerEvent.GetAllUserStatistics);

    // Listen for statistics response
    this.socketService.on<UserStatistics[] | UserStatistics>(
      ServerToClientEvent.AllUserStatistics,
      (response: UserStatistics[] | UserStatistics) => {
        console.log('Received statistics response:', response);
        
        // Convert response to array if it's not already
        let allStatistics: UserStatistics[] = [];
        
        if (Array.isArray(response)) {
          allStatistics = response;
        } else if (response && typeof response === 'object') {
          // If it's a single object or object with uid keys, convert to array
          if ('uid' in response) {
            // Single statistics object
            allStatistics = [response];
          } else {
            // Object with uid as keys
            allStatistics = Object.values(response);
          }
        }
        
        console.log('Processed statistics array:', allStatistics);
        
        // Match statistics to users
        this.users = this.users.map(user => {
          const stats = allStatistics.find(stat => stat && stat.uid === user.uid);
          
          if (stats) {
            const totalGamesPlayed = 
              (stats.numOfClassicPartiesPlayed || 0) + 
              (stats.numOfCTFPartiesPlayed || 0);
            
            const rawWinRate = totalGamesPlayed > 0 
              ? ((stats.numOfPartiesWon || 0) / totalGamesPlayed) * 100
              : 0;

            const winRate = Number(rawWinRate.toFixed(2));
        
            
            const totalGameDuration = stats.gameDurationsForPlayer && stats.gameDurationsForPlayer.length > 0
              ? stats.gameDurationsForPlayer.reduce((a, b) => a + b, 0)
              : 0;

            return {
              ...user,
              statistics: stats,
              totalGamesPlayed,
              winRate,
              totalGameDuration
            };
          }
          
          return {
            ...user,
            totalGamesPlayed: 0,
            winRate: 0,
            totalGameDuration: 0
          };
        });

        // Sort users by balance (or any other criteria you prefer)
        this.users.sort((a, b) => (b.balance || 0) - (a.balance || 0));
        
        this.isLoading = false;
        console.log('Processed users with statistics:', this.users);
      }
    );
  }

   formatDuration(seconds: number): string {
    if (!seconds || seconds === 0) return '00:00:00';
    
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    const secs = Math.floor(seconds % 60);
    
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`;
  }


  ngOnDestroy() {
    // Clean up socket listener
    this.socketService.off(ServerToClientEvent.UserStatistics);
  }
}