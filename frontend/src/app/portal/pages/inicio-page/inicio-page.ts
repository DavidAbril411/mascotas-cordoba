import { Component, inject, signal } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { form, FormField, required } from '@angular/forms/signals';
import { RouterLink } from '@angular/router';
import { Navbar } from '../../../core/layouts/navbar/navbar';
import { SesionService } from '../../../core/services/sesion-service';
import { AsistenteResource } from '../../api/resources/asistente-resource';
import { IConsulta } from '../../api/models/i-consulta';
import { IRespuesta } from '../../api/models/i-respuesta';
import { IMensaje } from '../../api/models/i-mensaje';

@Component({
  imports: [FormsModule, FormField, RouterLink, Navbar],
  providers: [AsistenteResource],
  selector: 'app-inicio-page',
  styleUrl: './inicio-page.scss',
  templateUrl: './inicio-page.html',
})
export class InicioPage {
  private _api = inject(AsistenteResource);
  private _sesion = inject(SesionService);

  readonly usuario = this._sesion.usuario;

  model = signal<IConsulta>({
    consulta: '',
  });

  form = form(this.model, (path) => {
    required(path.consulta, {
      message: 'Debe escribir una consulta.',
    });
  });

  mensajes = signal<IMensaje[]>([]);
  private _idConversacion: string | null = null; // F5 lo borra
  consultar(): void {
    if (!this.form().valid()) {
      this.form().markAsTouched();
      return;
    }
    const pregunta = this.model().consulta;
    this.mensajes.update((m) => [{ rol: 'usuario', texto: pregunta }, ...m]); // al principio
    this.form().reset({ consulta: '' }); // vacía el input sin mostrar el error
    if (!this.usuario()) {
      this.mensajes.update((m) => [
        {
          rol: 'asistente',
          texto: 'Para responder consultas sobre tus mascotas necesito que inicies sesión.',
        },
        ...m,
      ]);
      return;
    }
    this._api
      .consultar({ consulta: pregunta, idConversacion: this._idConversacion })
      .subscribe((r: IRespuesta) => {
        this._idConversacion = r.idConversacion;
        this.mensajes.update((m) => [{ rol: 'asistente', texto: r.respuesta }, ...m]);
      });
  }
}
