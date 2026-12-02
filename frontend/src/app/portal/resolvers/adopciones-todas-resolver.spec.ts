import { TestBed } from '@angular/core/testing';
import { ResolveFn } from '@angular/router';
import { adopcionesTodasResolver } from './adopciones-todas-resolver';

describe('adopcionesTodasResolver', () => {
  const executeResolver: ResolveFn<boolean> = (...resolverParameters) =>
    TestBed.runInInjectionContext(() => adopcionesTodasResolver(...resolverParameters));

  beforeEach(() => {
    TestBed.configureTestingModule({});
  });

  it('should be created', () => {
    expect(executeResolver).toBeTruthy();
  });
});
