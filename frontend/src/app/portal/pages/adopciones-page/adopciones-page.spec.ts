import { ComponentFixture, TestBed } from '@angular/core/testing';
import { AdopcionesPage } from './adopciones-page';

describe('AdopcionesPage', () => {
  let component: AdopcionesPage;
  let fixture: ComponentFixture<AdopcionesPage>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [AdopcionesPage],
    }).compileComponents();

    fixture = TestBed.createComponent(AdopcionesPage);
    component = fixture.componentInstance;
    await fixture.whenStable();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
