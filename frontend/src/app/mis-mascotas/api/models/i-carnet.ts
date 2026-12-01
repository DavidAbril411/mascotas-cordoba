import { IPractica } from './i-practica';

export interface ICarnet {
  nroRegMunicipal: number;
  nrm: string;
  nombre: string;
  nomEspecie: string;
  raza: string;
  sexo: string;
  anioNacimiento: number;
  microchip: string;
  propietario: string;
  cuilPropietario: string;
  fechaEmision: string;
  codVerificacion: string;
  practicas: IPractica[];
  imagen: string;
}
