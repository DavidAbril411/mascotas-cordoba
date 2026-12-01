import { ComponentFixture, TestBed } from '@angular/core/testing';
import { CarnetPage } from './carnet-page';

describe('CarnetPage', () => {
  let component: CarnetPage;
  let fixture: ComponentFixture<CarnetPage>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [CarnetPage],
    }).compileComponents();

    fixture = TestBed.createComponent(CarnetPage);
    component = fixture.componentInstance;
    await fixture.whenStable();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
