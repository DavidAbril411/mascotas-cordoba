import { TestBed } from '@angular/core/testing';
import { AsistenteResource } from './asistente-resource';

describe('AsistenteResource', () => {
  let service: AsistenteResource;

  beforeEach(() => {
    TestBed.configureTestingModule({});
    service = TestBed.inject(AsistenteResource);
  });

  it('should be created', () => {
    expect(service).toBeTruthy();
  });
});
