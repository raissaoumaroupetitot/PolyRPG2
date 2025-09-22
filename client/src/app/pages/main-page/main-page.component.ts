import { Component } from "@angular/core";
import { RouterLink } from "@angular/router";
import { FriendsBarComponent } from "@app/components/friends/friends-bar/friends-bar.component";
import { GlobalChatBoxComponent } from "@app/components/global-chat-box/global-chat-box.component";
import { HeaderComponent } from "@app/components/header/header.component";
@Component({
  selector: "app-main-page",
  standalone: true,
  templateUrl: "./main-page.component.html",
  styleUrls: ["./main-page.component.scss"],
  imports: [
    RouterLink,
    GlobalChatBoxComponent,
    FriendsBarComponent,
    HeaderComponent,
  ],
})
export class MainPageComponent {}
