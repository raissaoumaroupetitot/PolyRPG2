import { Component } from "@angular/core";
import { RouterLink } from "@angular/router";
import { HeaderComponent } from "@app/components/header/header.component";
@Component({
  selector: "app-main-page",
  standalone: true,
  templateUrl: "./main-page.component.html",
  styleUrls: ["./main-page.component.scss"],
  imports: [
    RouterLink,
    HeaderComponent,
  ],
})
export class MainPageComponent {}
