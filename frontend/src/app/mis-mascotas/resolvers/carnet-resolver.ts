import { ResolveFn } from '@angular/router';
import { inject } from '@angular/core';
import { MascotasResource } from '../api/resources/mascotas-resource';
import { ICarnet } from '../api/models/i-carnet';

export const carnetResolver: ResolveFn<ICarnet> = (route, state) => {
  return inject(MascotasResource).getCarnet(route.params['nrm']);
};
