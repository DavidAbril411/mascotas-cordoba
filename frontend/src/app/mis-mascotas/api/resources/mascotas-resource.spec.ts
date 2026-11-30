import { TestBed } from '@angular/core/testing';
import { MascotasResource } from './mascotas-resource';

describe('MascotasResource', () => {
  let service: MascotasResource;

  beforeEach(() => {
    TestBed.configureTestingModule({});
    service = TestBed.inject(MascotasResource);
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });
});
