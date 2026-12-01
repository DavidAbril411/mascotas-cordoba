import { Routes } from '@angular/router';
import { MascotasResource } from './api/resources/mascotas-resource';
import { mascotasResolver } from './resolvers/mascotas-resolver';
import { carnetResolver } from './resolvers/carnet-resolver';
import { ciudadanoGuard } from '../core/guards/ciudadano-guard';

export const routes: Routes = [
  { path: '', loadComponent: () => import('./pages/list-page/list-page').then(m => m.ListPage),
    resolve: {
      listado: mascotasResolver
    }, canActivate: [ciudadanoGuard], providers: [MascotasResource] },
  { path: 'carnet/:nrm', loadComponent: () => import('./pages/carnet-page/carnet-page').then(m => m.CarnetPage),
    resolve: {
      carnet: carnetResolver
    }, canActivate: [ciudadanoGuard], providers: [MascotasResource] }
];
