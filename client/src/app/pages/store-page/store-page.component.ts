import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { HeaderComponent } from "@app/components/header/header.component";

@Component({
  selector: 'app-store-page',
  standalone: true,
  imports: [HeaderComponent, RouterLink],
  templateUrl: './store-page.component.html',
  styleUrls: ['./store-page.component.scss', '../../../common/css/game-list-page.scss']
})
export class StorePageComponent {

}
