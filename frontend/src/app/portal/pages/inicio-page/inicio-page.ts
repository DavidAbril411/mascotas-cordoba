import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { form, FormField, required } from '@angular/forms/signals';
import { RouterLink } from '@angular/router';
import { Navbar } from '../../../core/layouts/navbar/navbar';
import { SesionService } from '../../../core/services/sesion-service';
import { AsistenteResource } from '../../api/resources/asistente-resource';
import { IConsulta } from '../../api/models/i-consulta';
import { IRespuesta } from '../../api/models/i-respuesta';

@Component({
  imports: [
    FormsModule,
    FormField,
    RouterLink,
    Navbar
  ],
  providers: [
    AsistenteResource
  ],
  selector: 'app-inicio-page',
  styleUrl: './inicio-page.scss',
  templateUrl: './inicio-page.html',
})
export class InicioPage {

  private _api = inject(AsistenteResource);
  private _sesion = inject(SesionService);

  readonly usuario = this._sesion.usuario;

  respuesta = signal<IRespuesta | null>(null);

  model = signal<IConsulta>({
    consulta: ''
  });

  form = form(this.model, (path) => {
    required(path.consulta, {
      message: 'Debe escribir una consulta.'
    });
  });

  limpiarRespuesta(): void {
    this.respuesta.set(null);
  }

  consultar(): void {
    if (!this.form().valid()) {
      this.form().markAsTouched();
      return;
    }

    if (!this.usuario()) {
      this.respuesta.set({
        respuesta: 'Para responder consultas sobre tus mascotas necesito que inicies sesión.'
      });
      return;
    }

    this._api.consultar(this.model()).subscribe((respuesta: IRespuesta) => {
      this.respuesta.set(respuesta);
    });
  }

}
