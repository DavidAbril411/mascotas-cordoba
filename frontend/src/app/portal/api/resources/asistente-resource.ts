import { inject, Service } from '@angular/core';
import { environment } from '../../../../environments/environment';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { IConsulta } from '../models/i-consulta';
import { IRespuesta } from '../models/i-respuesta';

@Service()
export class AsistenteResource {

  private readonly _baseUrl = `${environment.apiUrl}/asistente`;
  private _http: HttpClient = inject(HttpClient);

  consultar(consulta: IConsulta): Observable<IRespuesta> {
    return this._http.post<IRespuesta>(`${this._baseUrl}/consulta`, consulta);
  }

}
