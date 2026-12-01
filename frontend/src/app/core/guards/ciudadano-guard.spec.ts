import { TestBed } from '@angular/core/testing';
import { CanActivateFn } from '@angular/router';
import { ciudadanoGuard } from './ciudadano-guard';

describe('ciudadanoGuard', () => {
  const executeGuard: CanActivateFn = (...guardParameters) =>
    TestBed.runInInjectionContext(() => ciudadanoGuard(...guardParameters));

  beforeEach(() => {
    TestBed.configureTestingModule({});
  });

  it('should be created', () => {
    expect(executeGuard).toBeTruthy();
  });
});
