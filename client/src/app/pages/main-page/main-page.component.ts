import { Component } from '@angular/core';
import { RouterLink } from '@angular/router';
import { GlobalChatBoxComponent } from '@app/components/global-chat-box/global-chat-box.component';

@Component({
    selector: 'app-main-page',
    standalone: true,
    templateUrl: './main-page.component.html',
    styleUrls: ['./main-page.component.scss'],
    imports: [RouterLink, GlobalChatBoxComponent],
})
export class MainPageComponent {}
