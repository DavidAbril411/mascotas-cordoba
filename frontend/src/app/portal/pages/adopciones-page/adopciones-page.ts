import { Component, inject, input, signal } from '@angular/core';
import { TitleCasePipe } from '@angular/common';
import { Router } from '@angular/router';
import { form, FormField } from '@angular/forms/signals';
import { IAdopcion } from '../../api/models/i-adopcion';
import { Navbar } from '../../../core/layouts/navbar/navbar';
import { FiltrarPorPipe } from '../../../shared/pipes/filtrar-por-pipe';

@Component({
  imports: [
    TitleCasePipe,
    FiltrarPorPipe,
    FormField,
    Navbar
  ],
  selector: 'app-adopciones-page',
  styleUrl: './adopciones-page.scss',
  templateUrl: './adopciones-page.html',
})
export class AdopcionesPage {

  private _router = inject(Router);

  publicaciones = input.required<IAdopcion[]>();

  filtroEspecie = signal<string>('');
  filtroEspecieForm = form(this.filtroEspecie);

  filtroSexo = signal<string>('');
  filtroSexoForm = form(this.filtroSexo);

  verRefugio(idRefugio: number): void {
    this._router.navigate(['/refugios', idRefugio]);
  }

}