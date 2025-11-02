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
import { LogMessage } from "@app/interfaces/log-message";
import { ChatService } from "@app/services/sockets/chat/chat.service";
import { SocketCommunicationService } from "@app/services/sockets/socket-communication/socket-communication.service";
import { UserAccountService } from "@app/services/user-account/user-account/user-account.service";
import { MessageType } from '@common/interfaces/message-type';
import { TranslateModule, TranslateService } from "@ngx-translate/core";
import { Subscription } from "rxjs";
import { OnChanges, SimpleChanges } from "@angular/core";

@Component({
    selector: "app-chat-box",
    standalone: true,
    imports: [ChatMessageComponent, CommonModule, FormsModule, TranslateModule],
    templateUrl: "./chat-box.component.html",
    styleUrl: "./chat-box.component.scss",
})
export class ChatBoxComponent implements OnInit, OnChanges, AfterViewChecked, OnDestroy {
    @ViewChild("messageContainer") messageContainer: ElementRef<HTMLDivElement>;
    @ViewChild("logContainer") logContainer: ElementRef<HTMLDivElement>;
    @Input() isToggleable: boolean;
    @Input() areLogsVisible: boolean = false;
    @Input() isSidebarChannel?: boolean = false;
    @Input() roomCode: string | null = null;
    @Output() chatFocusChange = new EventEmitter<boolean>();

    messages: ChatMessage[] = [];
    logs: LogMessage[] = [];
    filteredLogs: LogMessage[] = [];
    newMessage: string = "";
    newLog: string = "";
    areLogsFiltered: boolean = false;
    chatType: string = "Messagerie";
    toggleIconImage: string = "./assets/images/icones/chat-message.png";
    roomPartnerUid?: string;
    private routeSub: Subscription;
    private isAtBottom = true;

    constructor(
        private chatService: ChatService,
        private route: ActivatedRoute,
        private socketCommunicationService: SocketCommunicationService,
        private userAccountService: UserAccountService,
        private translate: TranslateService
    ) {}

    get toggleIconClass() {
        return this.areLogsVisible ? "icon-logs" : "icon-chat";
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

    getActiveContainer() {
        return this.areLogsVisible ? this.logContainer : this.messageContainer;
    }

    onScroll() {
        const container = this.getActiveContainer();
        const element = container.nativeElement;
        this.isAtBottom =
            element.scrollHeight - element.scrollTop - element.clientHeight <=
            1;
    }

    ngOnInit() {
    const user = this.userAccountService.accountDetails();
    const myUid = user?.uid; 
    const participants = this.roomCode?.split('_') ?? []; 
    this.roomPartnerUid = participants.find(uid => uid !== myUid);
    if (!this.roomCode) {
        this.chatType = this.translate.instant('CHAT.TITLE');

        this.routeSub = this.route.queryParams.subscribe((params) => {
        this.roomCode = params["roomCode"] ?? null;
        this.loadMessages();
        });
    } else {
        this.loadMessages(); 
    }

    this.chatService.onMessageReceived((message: ChatMessage, type: MessageType) => {
        if (type === MessageType.ROOM && message.roomId === this.roomCode) {

            if (!message.senderUid) {
            this.messages.push(message);
            return;
            }

            const blocked = this.userAccountService.blockedUsers.some(
            u => u.uid === message.senderUid
            );
            const hasBlocked = this.userAccountService.isUserBlocked(message.senderUid);

            if (blocked || hasBlocked) return;

            this.messages.push(message);
        }
        });




        this.chatService.onLogReceived((message: LogMessage) => {
            // Translate the log message before adding it
            const translatedMessage = this.translateLogMessage(message.message);
            const translatedLog = { ...message, message: translatedMessage };
            
            if (this.isPlayerInLog(message)) {
                this.filteredLogs.push(translatedLog);
                this.logs.push(translatedLog);
            } else {
                this.logs.push(translatedLog);
            }
        });
        this.chatType = this.areLogsVisible ? 'CHAT.UNFILTERED_JOURNAL' : 'CHAT.TITLE';
    }

    ngAfterViewChecked() {
        this.scrollToBottom();
    }

    sendMessage() {
        if (!this.newMessage.trim() || this.areLogsVisible) return;

        const isBlocked = this.roomPartnerUid 
            ? this.userAccountService.blockedUsers.some(u => u.uid === this.roomPartnerUid)
            : false;

        const hasBeenBlocked = this.roomPartnerUid 
            ? this.userAccountService.isUserBlocked(this.roomPartnerUid)
            : false;

        if (isBlocked || hasBeenBlocked) {
            console.warn('Message non envoyé : blocage actif entre vous et cet utilisateur.');
            return;
        }

        this.chatService.sendMessage(this.newMessage, MessageType.ROOM, this.roomCode as string);
        this.newMessage = '';
        this.scrollToBottom();
    }


    ngOnDestroy() {
        if (this.routeSub) {
            this.routeSub.unsubscribe();
        }
    }

    toggleChatLogs() {
        if (this.isToggleable) {
            this.areLogsVisible = !this.areLogsVisible;
            this.chatType = this.translate.instant(
                this.areLogsVisible ? 'CHAT.UNFILTERED_JOURNAL' : 'CHAT.TITLE'
            );
        }
    }

    toggleLogsFilter() {
        this.areLogsFiltered = !this.areLogsFiltered;
        this.chatType = this.translate.instant(
            this.areLogsFiltered ? 'CHAT.FILTERED_JOURNAL' : 'CHAT.UNFILTERED_JOURNAL'
        );
    }

    private translateLogMessage(message: string): string {
        // Check if it's already a translated message (doesn't contain GAME.LOGS)
        if (!message.includes('GAME.LOGS.')) {
            return message;
        }

        const parts = message.split('|');
        const translationKey = parts[0];
        
        const params: { [key: string]: string } = {};
        for (let i = 1; i < parts.length; i++) {
            const [key, value] = parts[i].split(':');
            if (key && value) {
                if (key === 'itemKey') {
                    params['itemKey'] = this.translate.instant(value);
                } else {
                    params[key] = value;
                }
            }
        }

        return this.translate.instant(translationKey, params);
    }

    private isPlayerInLog(message: LogMessage) {
        return message.players.some(
            (player) => player.id === this.socketCommunicationService.socket.id
        );
    }

    private loadMessages() {
    if (this.roomCode) {
        this.chatService.getMessagesByRoom(this.roomCode).subscribe((messages) => {
        if (messages.length !== 0) {
            this.messages = messages.filter((m) => {
            if (!m.senderUid) return true;

            const blocked = this.userAccountService.blockedUsers.some(
                (u) => u.uid === m.senderUid
            );
            const hasBlocked = this.userAccountService.isUserBlocked(m.senderUid);

            return !blocked && !hasBlocked;
            });
        }
        });
    } else {
            this.chatService.getGlobalMessages().subscribe((messages: ChatMessage[]) => {
            this.messages = messages;
            });
        }
    }


    private scrollToBottom() {
        const container = this.getActiveContainer();
        if (container && this.isAtBottom) {
            container.nativeElement.scrollTop =
                container.nativeElement.scrollHeight;
        }
    }
}