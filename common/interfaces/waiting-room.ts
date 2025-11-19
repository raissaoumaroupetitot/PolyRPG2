export interface WaitingRoom {
  roomId: string;
  gameName: string;
  gameImage: string;
  gameDescription: string;
  gameMode: string;
  gameDimension: number;
  playerCount: number;
  maxPlayers: number;
  gameAvailability: string;
  entryFee: number;
  dropInEnabled: boolean;
  adminId: string;
}