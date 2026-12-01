import { inject, Service } from '@angular/core';
import { environment } from '../../../../environments/environment';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { IMascota } from '../models/i-mascota';
import { ICarnet } from '../models/i-carnet';

@Service()
export class MascotasResource {

  private readonly _baseUrl = `${environment.apiUrl}/mascotas`;
  private _http: HttpClient = inject(HttpClient);

  getMascotas(): Observable<IMascota[]> {
    return this._http.get<IMascota[]>(`${this._baseUrl}/listado`);
  }

  getCarnet(nroRegMunicipal: number): Observable<ICarnet> {
    return this._http.get<ICarnet>(`${this._baseUrl}/${nroRegMunicipal}/carnet`);
  }

}
