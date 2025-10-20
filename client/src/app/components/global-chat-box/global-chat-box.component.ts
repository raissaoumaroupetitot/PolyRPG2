import { CommonModule } from '@angular/common';
import { AfterViewChecked, Component, ElementRef, OnDestroy, OnInit, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ChatMessageComponent } from '@app/components/chat-message/chat-message.component';
import { ChatMessage } from '@app/interfaces/chat-message';
import { ChatService } from '@app/services/sockets/chat/chat.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { MessageType } from '@common/interfaces/message-type';
import { TranslateModule } from '@ngx-translate/core';
import { Subscription } from 'rxjs';

@Component({
    selector: 'app-global-chat-box',
    standalone: true,
    imports: [ChatMessageComponent, CommonModule, FormsModule, TranslateModule],
    templateUrl: './global-chat-box.component.html',
    styleUrl: './global-chat-box.component.scss',
})
export class GlobalChatBoxComponent implements OnInit, AfterViewChecked, OnDestroy {
    @ViewChild('messageContainer') messageContainer: ElementRef<HTMLDivElement>;

    messages: ChatMessage[] = [];
    newMessage: string = '';
    private messageSubscription: Subscription;
    private isAtBottom = true;

    constructor(
        private chatService: ChatService,
        private socketService: SocketCommunicationService
    ) {}

    async ngOnInit() {
        await this.socketService.connect();
        this.loadGlobalMessages();
        this.messageSubscription = new Subscription();
        
        this.chatService.onMessageReceived((message: ChatMessage, type: MessageType) => {
            if (type === MessageType.GLOBAL) {
                this.messages.push(message);
            }
        });
    }

    ngAfterViewChecked() {
        this.scrollToBottom();
    }

    ngOnDestroy() {
        if (this.messageSubscription) {
            this.messageSubscription.unsubscribe();
        }
    }

    sendMessage() {
        if (this.newMessage.trim()) {
            this.chatService.sendMessage(this.newMessage, MessageType.GLOBAL);
            this.newMessage = '';
        }
    }

    onScroll() {
        const element = this.messageContainer.nativeElement;
        this.isAtBottom = element.scrollHeight - element.scrollTop - element.clientHeight <= 1;
    }

    private loadGlobalMessages() {
        this.chatService.getGlobalMessages().subscribe((messages) => {
            this.messages = messages;
        });
    }

    private scrollToBottom() {
        if (this.messageContainer && this.isAtBottom) {
            this.messageContainer.nativeElement.scrollTop = this.messageContainer.nativeElement.scrollHeight;
        }
    }
}