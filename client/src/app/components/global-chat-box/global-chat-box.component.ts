import { CommonModule } from '@angular/common';
import { AfterViewChecked, Component, ElementRef, OnDestroy, OnInit, ViewChild, Output, EventEmitter } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { ChatMessageComponent } from '@app/components/chat-message/chat-message.component';
import { ChatMessage } from '@app/interfaces/chat-message';
import { ChatService } from '@app/services/sockets/chat/chat.service';
import { SocketCommunicationService } from '@app/services/sockets/socket-communication/socket-communication.service';
import { MessageType } from '@common/interfaces/message-type';
import { TranslateModule } from '@ngx-translate/core';
import { Subscription } from 'rxjs';
import { UserAccountService } from '@app/services/user-account/user-account/user-account.service';

@Component({
    selector: 'app-global-chat-box',
    standalone: true,
    imports: [ChatMessageComponent, CommonModule, FormsModule, TranslateModule],
    templateUrl: './global-chat-box.component.html',
    styleUrl: './global-chat-box.component.scss',
})
export class GlobalChatBoxComponent implements OnInit, AfterViewChecked, OnDestroy {
    @ViewChild('messageContainer') messageContainer: ElementRef<HTMLDivElement>;
    @Output() chatFocusChange = new EventEmitter<boolean>();

    messages: ChatMessage[] = [];
    newMessage: string = '';
    private messageSubscription: Subscription;
    private isAtBottom = true;
    currentTypingUser: string | null = null; 
    typingTimeout: any; 

    constructor(
        private chatService: ChatService,
        private socketService: SocketCommunicationService,
        private userAccountService: UserAccountService
    ) {
        this.chatService.initTypingListeners();
    }

    async ngOnInit() {
        await this.socketService.connect();
        this.userAccountService.getEveryUser();
        const sub = this.userAccountService.everyUser$.subscribe(() => {
            sub.unsubscribe(); 
            this.activateTypingListener(); 
        });
        this.loadGlobalMessages();
        
        this.messageSubscription = new Subscription();

        this.chatService.reloadGlobalMessages$.subscribe((reload) => {
            if (reload) {
            this.loadGlobalMessages();
            }
        });

        this.chatService.onMessageReceived((message: ChatMessage, type: MessageType) => {
            if (type !== MessageType.GLOBAL) return;
            if (this.isBlockedMessage(message)) return; 
            this.messages.push(message);
        });
        
        this.chatService.typingStatusChanged$.subscribe((payload) => {
            if (!payload) return; 

            if (payload.type !== MessageType.GLOBAL) return; 

            const uid = payload.uid; 
            const isFriend = this.userAccountService.friends.some(
                (f) => f.uid === uid
            ); 
            if (!isFriend) return;

            const isTyping = this.chatService.isUserTyping(uid); 

            if (isTyping) { 
                const user = this.userAccountService.getUserByUid(uid); 
                this.currentTypingUser = user?.username ?? ''; 
            } else {
                const user = this.userAccountService.getUserByUid(uid); 
                if (
                    user &&
                    this.currentTypingUser && 
                    this.currentTypingUser === user.username
                ) {
                    this.currentTypingUser = null; 
                }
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
            this.messages = messages.filter((m) => {
            if (!m.senderUid) return true;

            const blocked = this.userAccountService.blockedUsers.some(
                (u) => u.uid === m.senderUid
            );
            const hasBlocked = this.userAccountService.isUserBlocked(m.senderUid);

            return !blocked && !hasBlocked;
            });
        });
    }


    private scrollToBottom() {
        if (this.messageContainer && this.isAtBottom) {
            this.messageContainer.nativeElement.scrollTop = this.messageContainer.nativeElement.scrollHeight;
        }
    }

    private isBlockedMessage(msg: ChatMessage): boolean {
        if (!msg.senderUid) return false;

        const iBlockedThem = this.userAccountService.isUserBlocked(msg.senderUid);
        const theyBlockedMe = this.userAccountService.blockedUsers.some(u => u.uid === msg.senderUid);
        return iBlockedThem || theyBlockedMe;
    }

    onInputChange() {
        this.chatService.sendTyping('global', MessageType.GLOBAL); 
        clearTimeout(this.typingTimeout); 
        this.typingTimeout = setTimeout(() => {
            this.chatService.sendStopTyping('global', MessageType.GLOBAL);
        }, 1000);
    }

    private activateTypingListener() {
        this.chatService.typingStatusChanged$.subscribe((payload) => {
            if (!payload) return;
            if (payload.type !== MessageType.GLOBAL) return;

            const uid = payload.uid;

            const isFriend = this.userAccountService.friends.some(f => f.uid === uid);
            if (!isFriend) return;

            const isTyping = this.chatService.isUserTyping(uid);

            if (isTyping) {
                const user = this.userAccountService.getUserByUid(uid);
                this.currentTypingUser = user?.username ?? null;
            } else {
                this.currentTypingUser = null;
            }
        });
    }
        
    onFocus() {
        this.chatFocusChange.emit(true);
    }

    onBlur() {
        this.chatFocusChange.emit(false);
    }

}