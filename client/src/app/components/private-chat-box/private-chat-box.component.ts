import { CommonModule } from "@angular/common";
import {
    AfterViewChecked,
    Component,
    ElementRef,
    EventEmitter,
    Input,
    OnDestroy,
    OnInit,
    Output,
    ViewChild,
} from "@angular/core";
import { FormsModule } from "@angular/forms";
import { ActivatedRoute } from "@angular/router";
import { ChatMessageComponent } from "@app/components/chat-message/chat-message.component";
import { ChatMessage } from "@app/interfaces/chat-message";
import { ChatService } from "@app/services/sockets/chat/chat.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { Subscription } from "rxjs";
import { OnChanges, SimpleChanges } from "@angular/core";
import { MessageType } from '@common/interfaces/message-type';

@Component({
    selector: "app-private-chat-box",
    standalone: true,
    imports: [ChatMessageComponent, CommonModule, FormsModule],
    templateUrl: "./private-chat-box.component.html",
    styleUrl: "./private-chat-box.component.scss",
})
export class PrivateChatBoxComponent implements OnInit, OnChanges, AfterViewChecked, OnDestroy {
    @ViewChild("messageContainer") messageContainer: ElementRef<HTMLDivElement>;
    @Input() isToggleable: boolean;
    @Input() isSidebarChannel?: boolean = false;
    @Input() roomCode: string | null = null;
    @Output() chatFocusChange = new EventEmitter<boolean>();

    messages: ChatMessage[] = [];
    newMessage: string = "";
    chatType: string = "Messagerie";
    toggleIconImage: string = "./assets/images/icones/chat-message.png";
    private routeSub: Subscription;
    private isAtBottom = true;

    constructor(
        private chatService: ChatService,
        private route: ActivatedRoute,
        private socketCommunicationService: SocketCommunicationService,
        private userAccountService: UserAccountService
    ) {}

    get toggleIconClass() {
        return "icon-chat";
    }

    get messagesContainerClass() {
        return {
            "past-messages": true,
            "sidebar-channel": this.isSidebarChannel,
        };
    }

    onFocus() {
        this.chatFocusChange.emit(true);
    }

    ngOnChanges(changes: SimpleChanges): void {
        if (changes['roomCode'] && !changes['roomCode'].firstChange) {
        this.messages = [];
        this.loadMessages();
        this.scrollToBottom();
        }
    }

    onBlur() {
        this.chatFocusChange.emit(false);
    }

    onScroll() {
        const container = this.messageContainer;
        const element = container.nativeElement;
        this.isAtBottom =
            element.scrollHeight - element.scrollTop - element.clientHeight <=
            1;
    }

    async ngOnInit() {
        console.log('PrivateChatBoxComponent ngOnInit — roomCode =', this.roomCode);
        await this.socketCommunicationService.connect();
        if (!this.roomCode) {
            this.routeSub = this.route.queryParams.subscribe((params) => {
            this.roomCode = params["roomCode"] ?? null;
            this.loadMessages();
            });
        } else {
            this.loadMessages(); 
        }

        this.chatService.onMessageReceived((message: ChatMessage, type: MessageType) => {
            const isPrivateType =
                type === MessageType.PRIVATE ||
                (type === MessageType.ROOM && message.roomId?.startsWith('private_'));
            const sameRoom = message.roomId === this.roomCode;

            console.log('[PrivateChatBox] rx',
                { type, msgRoom: message.roomId, thisRoom: this.roomCode, isPrivateType, sameRoom, message });

            if (isPrivateType && sameRoom) {
                this.messages.push(message);
                this.scrollToBottom();
            } else {
                console.log('[PrivateChatBox] ignored message');
            }
            });

    this.chatType = "Messagerie";
    }

    ngAfterViewChecked() {
        this.scrollToBottom();
    }

    sendPrivateMessage(event?: any) {
        event.preventDefault();
        console.log('PrivateChatBoxComponent.sendMessage called');
        if (this.newMessage.trim()) {
            const user = this.userAccountService.accountDetails();
            const username = user?.username || '';
            const message: ChatMessage = {
                id: Date.now(),
                timestamp: new Date(),
                username,
                senderUid: user?.uid ?? '',
                roomId: this.roomCode!,
                message: this.newMessage,
            };
            
            this.messages.push(message)
            console.log('Sending from component, MessageType.PRIVATE =', MessageType.PRIVATE, 'MessageType =', MessageType);
            this.chatService.sendMessage(
                this.newMessage,
                MessageType.PRIVATE,
                this.roomCode ?? undefined
            );

            this.newMessage = '';
            this.scrollToBottom();
        }
    }

    ngOnDestroy() {
        if (this.routeSub) {
            this.routeSub.unsubscribe();
        }
    }

    private loadMessages() {
        if (this.roomCode) {
            this.chatService.getMessagesByType(MessageType.PRIVATE, this.roomCode).subscribe((messages: ChatMessage[]) => {
                this.messages = messages;
            });
        }
    }

    private scrollToBottom() {
        const container = this.messageContainer;
        if (container && this.isAtBottom) {
            container.nativeElement.scrollTop =
                container.nativeElement.scrollHeight;
        }
    }
}

