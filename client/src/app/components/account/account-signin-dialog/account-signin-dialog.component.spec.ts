import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AccountSigninDialogComponent } from './account-signin-dialog.component';

describe('AccountSigninDialogComponent', () => {
  let component: AccountSigninDialogComponent;
  let fixture: ComponentFixture<AccountSigninDialogComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AccountSigninDialogComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(AccountSigninDialogComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
