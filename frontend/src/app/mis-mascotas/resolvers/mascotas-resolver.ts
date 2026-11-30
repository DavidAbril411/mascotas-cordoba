import { ResolveFn } from '@angular/router';
import { inject } from '@angular/core';
import { MascotasResource } from '../api/resources/mascotas-resource';
import { IMascota } from '../api/models/i-mascota';

export const mascotasResolver: ResolveFn<IMascota[]> = (route, state) => {
  return inject(MascotasResource).getMascotas();
};
