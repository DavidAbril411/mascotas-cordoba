/* ------------------------------------------
   Sistema de Gestión Veterinaria: PROCEDIMIENTOS (create or alter: se puede volver a correr sin perder datos)
   Correr en cada base: veterinaria_1, veterinaria_2, veterinaria_3 y
   veterinaria_4 (cambiar el use de abajo).
   Orden: 1-tablas, 2-procedimientos, datos-veterinaria-N.
   ------------------------------------------ */
use veterinaria_1
go

/* ------------------------------------------
   Procedimiento: get_mascotas_pendientes
   Mascotas que todavía no tienen número de registro municipal (NRM),
   con los datos de su responsable principal en la misma fila.
   ------------------------------------------ */
create or alter procedure dbo.get_mascotas_pendientes
as
begin

  select idInterno            = convert(varchar(20), m.id_mascota),
         nombre               = m.nombre,
         especie              = e.desc_especie,
         raza                 = r.nom_raza,
         sexo                 = m.sexo,
         fechaNacimiento      = convert(varchar(10), m.fecha_nacimiento, 23),
         pelaje               = concat_ws(', ', m.color, m.pelaje),
         microchip            = m.microchip,
         vive                 = m.vive,
         cuilResponsable      = p.nro_documento,
         apellidoResponsable  = p.apellido,
         nombreResponsable    = p.nombre,
         correoResponsable    = p.correo,
         telefonoResponsable  = p.telefono,
         domicilioResponsable = p.domicilio
    from dbo.mascotas m (nolock)
         join dbo.especies e (nolock)
           on m.cod_especie = e.cod_especie
         left join dbo.razas r (nolock)
           on m.cod_especie = r.cod_especie
          and m.id_raza     = r.id_raza
         left join dbo.responsables_mascotas rm (nolock)
           on m.id_mascota  = rm.id_mascota
          and rm.principal  = 1
          and rm.fecha_hasta is null
         left join dbo.personas p (nolock)
           on rm.id_persona = p.id_persona
   where m.nro_reg_municipal is null
   order by m.id_mascota

end
go

-- execute dbo.get_mascotas_pendientes

/* ------------------------------------------
   Procedimiento: act_nro_reg_municipal
   Guarda el NRM que informó la Municipalidad.
   ------------------------------------------ */
create or alter procedure dbo.act_nro_reg_municipal
(
 @id_mascota			integer,
 @nro_reg_municipal		integer,
 @actualizadas			integer		output
)
as
begin

  set nocount on

  update dbo.mascotas
     set nro_reg_municipal = @nro_reg_municipal
   where id_mascota = @id_mascota

  set @actualizadas = @@rowcount

  set nocount off

end
go

-- declare @n integer execute dbo.act_nro_reg_municipal @id_mascota=1, @nro_reg_municipal=1, @actualizadas=@n output select @n

/* ------------------------------------------
   Procedimiento: get_atenciones
   Atenciones de las mascotas que ya tienen NRM, "planchadas":
   una fila por cada renglón del detalle de la atención (cada vacuna,
   desparasitación o intervención por separado), con los datos de la
   atención repetidos.
   ------------------------------------------ */
create or alter procedure dbo.get_atenciones
as
begin

  select nroRegMunicipal      = m.nro_reg_municipal,
         vive                 = m.vive,
         fechaAtencion        = convert(varchar(10), a.fecha_atencion, 23),
         codTipoAtencion = d.cod_tipo_atencion,
         -- renglón 1, 2, 3... dentro de la atención y el tipo, sin huecos aunque falte algún nro_detalle
         nroDetalle = row_number() over (partition by a.id_mascota, a.nro_atencion, d.cod_tipo_atencion
                                             order by d.nro_detalle),
         detalle = case
                     when d.cod_vacuna is not null
                     then 'Vacuna ' + v.nom_vacuna + isnull(', lote ' + d.lote_vacuna, '')
                     else concat_ws('. ', d.intervencion, d.indicaciones)
                   end,
         fechaProxima = convert(varchar(10), isnull(d.fecha_prox_vacunacion,
         a.fecha_prox_atencion), 23),
         cuilProfesional      = p.nro_documento,
         apellidoProfesional  = p.apellido,
         nombreProfesional    = p.nombre,
         correoProfesional    = p.correo,
         matriculaProfesional = f.matricula_profesional
    from dbo.atencion_sanitaria a (nolock)
         join dbo.mascotas m (nolock)
           on a.id_mascota = m.id_mascota
         join dbo.detalle_atencion_sanitaria d (nolock)
           on a.id_mascota   = d.id_mascota
          and a.nro_atencion = d.nro_atencion
         left join dbo.vacunas v (nolock)
           on d.cod_vacuna = v.cod_vacuna
         join dbo.profesionales f (nolock)
           on a.id_profesional = f.id_persona
         join dbo.personas p (nolock)
           on f.id_persona = p.id_persona
   where m.nro_reg_municipal is not null
   order by a.fecha_atencion, m.nro_reg_municipal, d.cod_tipo_atencion, d.nro_detalle

end
go

-- execute dbo.get_atenciones
