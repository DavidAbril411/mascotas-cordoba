import { Component, inject, input } from '@angular/core';
import { Router } from '@angular/router';
import { ICarnet } from '../../api/models/i-carnet';
import { Navbar } from '../../../core/layouts/navbar/navbar';

@Component({
  imports: [
    Navbar
  ],
  selector: 'app-carnet-page',
  styleUrl: './carnet-page.scss',
  templateUrl: './carnet-page.html',
})
export class CarnetPage {

  private _router = inject(Router);

  carnet = input.required<ICarnet>();

  back(): void {
    this._router.navigate(['/mis-mascotas']);
  }

}
