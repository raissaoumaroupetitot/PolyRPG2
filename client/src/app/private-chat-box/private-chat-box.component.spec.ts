import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PrivateChatBoxComponent } from './private-chat-box.component';

describe('PrivateChatBoxComponent', () => {
  let component: PrivateChatBoxComponent;
  let fixture: ComponentFixture<PrivateChatBoxComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [PrivateChatBoxComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(PrivateChatBoxComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
