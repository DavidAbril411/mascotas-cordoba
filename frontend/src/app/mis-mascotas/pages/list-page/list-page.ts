import { Component, input } from '@angular/core';
import { RouterLink } from '@angular/router';
import { IMascota } from '../../api/models/i-mascota';
import { Navbar } from '../../../core/layouts/navbar/navbar';

@Component({
  imports: [
    RouterLink,
    Navbar
  ],
  selector: 'app-list-page',
  styleUrl: './list-page.scss',
  templateUrl: './list-page.html',
})
export class ListPage {

  listado = input.required<IMascota[]>();

}
