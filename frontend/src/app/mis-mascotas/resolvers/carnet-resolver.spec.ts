import { TestBed } from '@angular/core/testing';
import { ResolveFn } from '@angular/router';
import { carnetResolver } from './carnet-resolver';

describe('carnetResolver', () => {
  const executeResolver: ResolveFn<boolean> = (...resolverParameters) =>
    TestBed.runInInjectionContext(() => carnetResolver(...resolverParameters));

  beforeEach(() => {
    TestBed.configureTestingModule({});
  });

  it('should be created', () => {
    expect(executeResolver).toBeTruthy();
  });
});
