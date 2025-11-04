import { Component, Input } from '@angular/core';
import { Challenge } from '@common/interfaces/challenges';

@Component({
  selector: 'app-challenge-card',
  standalone: true,
  imports: [],
  templateUrl: './challenge-card.component.html',
  styleUrl: './challenge-card.component.scss'
})
export class ChallengeCardComponent {
  @Input() challenge: Challenge;
  @Input() currentValue: number;
}
