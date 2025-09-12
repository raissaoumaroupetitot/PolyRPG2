import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AccountSignupDialogComponent } from './account-signup-dialog.component';

describe('AccountSignupDialogComponent', () => {
  let component: AccountSignupDialogComponent;
  let fixture: ComponentFixture<AccountSignupDialogComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AccountSignupDialogComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(AccountSignupDialogComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
