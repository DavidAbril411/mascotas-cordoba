use mascotas_cba
go

/* ------------------------------------------
   Procedimiento: get_ciudadano
   ------------------------------------------ */
create or alter procedure dbo.get_ciudadano
(
 @cuil			varchar(11)
)
as
begin

  select idCiudadano = id_ciudadano,
         apellido    = apellido,
         nombre      = nombre,
         cuil        = cuil,
         correo      = correo
    from dbo.ciudadanos (nolock)
   where cuil = @cuil

end
go

-- execute dbo.get_ciudadano @cuil='20123456789'

/* ------------------------------------------
   Procedimiento: ins_refugio
   ------------------------------------------ */
create or alter procedure dbo.ins_refugio
(
 @razon_social				varchar(255),
 @correo					varchar(255),
 @telefono					varchar(20)		= null,
 @domicilio					varchar(255)	= null,
 @habilitacion_municipal	varchar(20),
 @apellido					varchar(40),
 @nombre					varchar(100),
 @cuil						varchar(11),
 @clave						varchar(20),
 @correo_responsable		varchar(255),
 @telefono_responsable		varchar(20)		= null,
 @domicilio_responsable		varchar(255)	= null,
 @id_refugio				integer			output
)
as
begin

  set nocount on

  declare @id_responsable integer

  if trim(@telefono) = ''
     set @telefono = null
  if trim(@domicilio) = ''
     set @domicilio = null
  if trim(@telefono_responsable) = ''
     set @telefono_responsable = null
  if trim(@domicilio_responsable) = ''
     set @domicilio_responsable = null

  insert into dbo.ciudadanos(apellido, nombre, cuil, clave, correo, telefono, domicilio, habilitado)
  values(upper(trim(@apellido)),
         upper(trim(@nombre)),
         trim(@cuil),
         @clave,
         trim(@correo_responsable),
         trim(@telefono_responsable),
         upper(trim(@domicilio_responsable)),
         1)

  set @id_responsable = @@identity

  insert into dbo.refugios(razon_social, correo, telefono, domicilio, habilitacion_municipal, id_responsable)
  values(upper(trim(@razon_social)),
         trim(@correo),
         trim(@telefono),
         upper(trim(@domicilio)),
         upper(trim(@habilitacion_municipal)),
         @id_responsable)

  set @id_refugio = @@identity

  set nocount off

end
go

-- declare @id integer execute dbo.ins_refugio @razon_social='REFUGIO PATITAS', @correo='patitas@refugio.org', @habilitacion_municipal='HM-0002', @apellido='GOMEZ', @nombre='ANA', @cuil='27234567894', @clave='clave123', @correo_responsable='ana@mail.com', @id_refugio=@id output select @id

/* ------------------------------------------
   Procedimiento: get_usuario
   Inicia sesión cualquier ciudadano habilitado. Si es responsable
   de un refugio trae también el refugio (si no, idRefugio = 0).
   ------------------------------------------ */
create or alter procedure dbo.get_usuario
(
 @cuil			varchar(11),
 @clave			varchar(20)
)
as
begin

  select top 1
         idCiudadano = c.id_ciudadano,
         apellido    = c.apellido,
         nombre      = c.nombre,
         cuil        = c.cuil,
         correo      = c.correo,
         idRefugio   = isnull(r.id_refugio, 0),
         razonSocial = r.razon_social
    from dbo.ciudadanos c (nolock)
         left join dbo.refugios r (nolock)
           on c.id_ciudadano = r.id_responsable
   where c.cuil       = @cuil
     and c.clave      = @clave
     and c.habilitado = 1
   order by r.id_refugio

end
go

-- execute dbo.get_usuario @cuil='20123456789', @clave='123456'

/* ------------------------------------------
   Procedimiento: get_especies
   ------------------------------------------ */
create or alter procedure dbo.get_especies
as
begin

  select codigo = nro_valor_dominio,
         nombre = nom_valor_dominio
    from dbo.dominio_rasgos_mascotas (nolock)
   where cod_rasgo = 'ESP'
   order by nom_valor_dominio

end
go

-- execute dbo.get_especies

/* ------------------------------------------
   Procedimiento: get_publicaciones
   ------------------------------------------ */
create or alter procedure dbo.get_publicaciones
(
 @id_refugio		integer
)
as
begin

  select nroPublicacion         = p.nro_publicacion,
         nrm                    = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre                 = m.nombre,
         nomEspecie             = iif(m.sexo = 'H', left(d.nom_valor_dominio, len(d.nom_valor_dominio) - 1) + 'a', d.nom_valor_dominio),
         sexo                   = m.sexo,
         edad                   = case
                                    when m.año_nacimiento is null then null
                                    when year(getdate()) - m.año_nacimiento = 1 then '1 año'
                                    else convert(varchar(5), year(getdate()) - m.año_nacimiento) + ' años'
                                  end,
         raza                   = r.valor_caracteristica,
         caracteristicasMascota = p.caracteristicas_mascota,
         condicionAdopcion      = p.condicion_adopcion,
         foto                   = p.foto,
         estadoPublicacion      = p.estado_publicacion
    from dbo.publicaciones_adopcion p (nolock)
         join dbo.mascotas m (nolock)
           on p.nro_reg_municipal = m.nro_reg_municipal
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.caracteristicas_mascotas r (nolock)
           on m.nro_reg_municipal = r.nro_reg_municipal
          and r.cod_rasgo         = 'RAZ'
   where p.id_refugio = @id_refugio
   order by p.nro_publicacion

end
go

/* ------------------------------------------
   Procedimiento: get_mascotas_refugio
   Mascotas del refugio con su publicación (sin la foto).
   Lo usa el asistente virtual.
   ------------------------------------------ */
create or alter procedure dbo.get_mascotas_refugio
(
 @id_refugio		integer
)
as
begin

  select nroPublicacion         = p.nro_publicacion,
         nrm                    = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre                 = m.nombre,
         nomEspecie             = iif(m.sexo = 'H', left(d.nom_valor_dominio, len(d.nom_valor_dominio) - 1) + 'a', d.nom_valor_dominio),
         sexo                   = m.sexo,
         edad                   = case
                                    when m.año_nacimiento is null then null
                                    when year(getdate()) - m.año_nacimiento = 1 then '1 año'
                                    else convert(varchar(5), year(getdate()) - m.año_nacimiento) + ' años'
                                  end,
         raza                   = r.valor_caracteristica,
         caracteristicasMascota = p.caracteristicas_mascota,
         condicionAdopcion      = p.condicion_adopcion,
         estadoPublicacion = case p.estado_publicacion
                                 when 'A' then 'Activa'
                                 when 'P' then 'Pausada'
                                 when 'F' then 'Finalizada'
                                 else 'Sin publicación'
                               end
    from dbo.mascotas m (nolock)
         left join dbo.publicaciones_adopcion p (nolock)
           on m.nro_reg_municipal = p.nro_reg_municipal
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.caracteristicas_mascotas r (nolock)
           on m.nro_reg_municipal = r.nro_reg_municipal
          and r.cod_rasgo         = 'RAZ'
   where m.id_refugio = @id_refugio
   order by m.nombre

end
go

-- execute dbo.get_mascotas_refugio @id_refugio=1

/* ------------------------------------------
   Procedimiento: ins_publicacion
   ------------------------------------------ */
create or alter procedure dbo.ins_publicacion
(
 @id_refugio				integer,
 @nombre					varchar(100),
 @cod_especie				smallint,
 @sexo						varchar(1),
 @anio_nacimiento			smallint		= null,
 @raza						varchar(255)	= null,
 @caracteristicas_mascota	varchar(4000),
 @condicion_adopcion		varchar(4000),
 @foto						varchar(max),
 @nro_publicacion			integer			output
)
as
begin

  set nocount on

  declare @nro_reg_municipal integer

  if trim(@raza) = ''
     set @raza = null

  insert into dbo.mascotas(nombre, sexo, año_nacimiento, microchip, vive, id_responsable, id_refugio)
  values(trim(@nombre),
         @sexo,
         @anio_nacimiento,
         null,
         1,
         null,
         @id_refugio)

  set @nro_reg_municipal = @@identity

  insert into dbo.caracteristicas_mascotas(nro_reg_municipal, cod_rasgo, nro_caracteristica, nro_valor_dominio, valor_caracteristica)
  values(@nro_reg_municipal, 'ESP', 1, @cod_especie, null)

  if @raza is not null
     insert into dbo.caracteristicas_mascotas(nro_reg_municipal, cod_rasgo, nro_caracteristica, nro_valor_dominio, valor_caracteristica)
     values(@nro_reg_municipal, 'RAZ', 1, null, trim(@raza))

  insert into dbo.publicaciones_adopcion(nro_reg_municipal, id_refugio, fecha_publicacion, caracteristicas_mascota, condicion_adopcion, foto, estado_publicacion)
  values(@nro_reg_municipal,
         @id_refugio,
         getdate(),
         trim(@caracteristicas_mascota),
         trim(@condicion_adopcion),
         @foto,
         'A')

  set @nro_publicacion = @@identity

  set nocount off

end
go

-- declare @nro integer execute dbo.ins_publicacion @id_refugio=1, @nombre='Mora', @cod_especie=1, @sexo='H', @anio_nacimiento=2024, @caracteristicas_mascota='Perrita cariñosa.', @condicion_adopcion='Entrevista previa.', @foto='data:image/jpeg;base64,...', @nro_publicacion=@nro output select @nro

/* ------------------------------------------
   Procedimiento: act_publicacion
   ------------------------------------------ */
create or alter procedure dbo.act_publicacion
(
 @nro_publicacion		integer,
 @id_refugio			integer,
 @estado_publicacion	varchar(1)
)
as
begin

  set nocount on

  update dbo.publicaciones_adopcion
     set estado_publicacion = @estado_publicacion
   where nro_publicacion    = @nro_publicacion
     and id_refugio         = @id_refugio
     and estado_publicacion <> 'F'

  set nocount off

end
go

-- execute dbo.act_publicacion @nro_publicacion=1, @id_refugio=1, @estado_publicacion='P'

/* ------------------------------------------
   Procedimiento: get_veterinarias
   ------------------------------------------ */
create or alter procedure dbo.get_veterinarias
as
begin

  select idVeterinaria = v.id_veterinaria,
         razonSocial   = v.razon_social,
         domicilio     = v.domicilio,
         telefono      = v.telefono,
         correo        = v.correo,
         horarios      = h.valor,
         servicios     = (select string_agg(t.desc_tipo_atencion, ', ') within group (order by t.desc_tipo_atencion)
                            from string_split(s.valor, ',') c
                                 join dbo.tipos_atencion_sanitaria t (nolock)
                                   on trim(c.value) = t.cod_tipo_atencion)
    from dbo.veterinarias v (nolock)
         join dbo.configuracion_veterinatarias e (nolock)
           on v.id_veterinaria = e.id_veterinaria
          and e.cod_atributo   = 'ESTADO'
          and e.valor          = 'A'
         left join dbo.configuracion_veterinatarias h (nolock)
           on v.id_veterinaria = h.id_veterinaria
          and h.cod_atributo   = 'HORARIOS'
         left join dbo.configuracion_veterinatarias s (nolock)
           on v.id_veterinaria = s.id_veterinaria
          and s.cod_atributo   = 'SERVICIOS'
   order by v.razon_social

end
go

-- execute dbo.get_veterinarias

/* ------------------------------------------
   Procedimiento: get_tipos_atencion
   ------------------------------------------ */
create or alter procedure dbo.get_tipos_atencion
as
begin

  select codigo = cod_tipo_atencion,
         nombre = desc_tipo_atencion
    from dbo.tipos_atencion_sanitaria (nolock)
   order by desc_tipo_atencion

end
go

-- execute dbo.get_tipos_atencion

/* ------------------------------------------
   Procedimiento: get_refugios
   ------------------------------------------ */
create or alter procedure dbo.get_refugios
(
 @id_refugio		integer		= null
)
as
begin

  select idRefugio         = r.id_refugio,
         razonSocial       = r.razon_social,
         domicilio         = r.domicilio,
         telefono          = r.telefono,
         correo            = r.correo,
         horarios          = (select string_agg(h.dias + ' de ' + convert(varchar(5), h.hora_desde, 108) + ' a ' + convert(varchar(5), h.hora_hasta, 108), ' · ') within group (order by h.nro_horario)
                                from dbo.horarios_refugios h (nolock)
                               where h.id_refugio = r.id_refugio),
         cantPublicaciones = (select count(*)
                                from dbo.publicaciones_adopcion p (nolock)
                               where p.id_refugio         = r.id_refugio
                                 and p.estado_publicacion = 'A')
    from dbo.refugios r (nolock)
         join dbo.ciudadanos c (nolock)
           on r.id_responsable = c.id_ciudadano
   where c.habilitado = 1
     and (r.id_refugio = @id_refugio or @id_refugio is null)
   order by r.razon_social

end
go

-- execute dbo.get_refugios
-- execute dbo.get_refugios @id_refugio=1

/* ------------------------------------------
   Procedimiento: get_publicaciones_activas
   ------------------------------------------ */
create or alter procedure dbo.get_publicaciones_activas
(
 @id_refugio		integer
)
as
begin

  select nroPublicacion         = p.nro_publicacion,
         nrm                    = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre                 = m.nombre,
         nomEspecie             = iif(m.sexo = 'H', left(d.nom_valor_dominio, len(d.nom_valor_dominio) - 1) + 'a', d.nom_valor_dominio),
         sexo                   = m.sexo,
         edad                   = case
                                    when m.año_nacimiento is null then null
                                    when year(getdate()) - m.año_nacimiento = 1 then '1 año'
                                    else convert(varchar(5), year(getdate()) - m.año_nacimiento) + ' años'
                                  end,
         raza                   = r.valor_caracteristica,
         caracteristicasMascota = p.caracteristicas_mascota,
         condicionAdopcion      = p.condicion_adopcion,
         foto                   = p.foto,
         estadoPublicacion      = p.estado_publicacion
    from dbo.publicaciones_adopcion p (nolock)
         join dbo.refugios f (nolock)
           on p.id_refugio = f.id_refugio
         join dbo.ciudadanos c (nolock)
           on f.id_responsable = c.id_ciudadano
          and c.habilitado     = 1
         join dbo.mascotas m (nolock)
           on p.nro_reg_municipal = m.nro_reg_municipal
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.caracteristicas_mascotas r (nolock)
           on m.nro_reg_municipal = r.nro_reg_municipal
          and r.cod_rasgo         = 'RAZ'
   where p.id_refugio         = @id_refugio
     and p.estado_publicacion = 'A'
   order by p.nro_publicacion

end
go

-- execute dbo.get_publicaciones_activas @id_refugio=1

/* ------------------------------------------
   Procedimiento: get_veterinarias_integracion
   Veterinarias activas con la configuración que hace falta para
   consumir sus servicios (una columna por atributo).
   ------------------------------------------ */
create or alter procedure dbo.get_veterinarias_integracion
as
begin

  select idVeterinaria = v.id_veterinaria,
         razonSocial   = v.razon_social,
         tecnologia    = t.valor,
         url           = u.valor,
         parametros    = p.valor,
         apiKey        = k.valor
    from dbo.veterinarias v (nolock)
         join dbo.configuracion_veterinatarias e (nolock)
           on v.id_veterinaria = e.id_veterinaria
          and e.cod_atributo   = 'ESTADO'
          and e.valor          = 'A'
         left join dbo.configuracion_veterinatarias t (nolock)
           on v.id_veterinaria = t.id_veterinaria
          and t.cod_atributo   = 'TECNOLOGIA'
         left join dbo.configuracion_veterinatarias u (nolock)
           on v.id_veterinaria = u.id_veterinaria
          and u.cod_atributo   = 'URL'
         left join dbo.configuracion_veterinatarias p (nolock)
           on v.id_veterinaria = p.id_veterinaria
          and p.cod_atributo   = 'PARAMETROS'
         left join dbo.configuracion_veterinatarias k (nolock)
           on v.id_veterinaria = k.id_veterinaria
          and k.cod_atributo   = 'API_KEY'
   order by v.id_veterinaria

end
go

-- execute dbo.get_veterinarias_integracion

/* ------------------------------------------
   Procedimiento: ins_mascota_veterinaria
   Registra en el Registro Único una mascota que mandó una veterinaria.
   Si ya existe (mismo microchip, o mismo nombre + año de nacimiento +
   responsable) devuelve su NRM; si no, la da de alta con su responsable
   (si todavía no es ciudadano), especie, raza y pelaje.
   ------------------------------------------ */
create or alter procedure dbo.ins_mascota_veterinaria
(
 @nombre					varchar(100),
 @especie					varchar(100),
 @raza						varchar(255)	= null,
 @sexo						varchar(1),
 @fecha_nacimiento			date			= null,
 @pelaje					varchar(255)	= null,
 @microchip					varchar(20)		= null,
 @vive						bit,
 @cuil_responsable			varchar(11),
 @apellido_responsable		varchar(40),
 @nombre_responsable		varchar(100),
 @correo_responsable		varchar(255)	= null,
 @telefono_responsable		varchar(20)		= null,
 @domicilio_responsable		varchar(255)	= null,
 @nro_reg_municipal			integer			output
)
as
begin

  set nocount on

  declare @id_responsable	integer,
          @anio_nacimiento	smallint,
          @nro_especie		smallint

  if trim(@raza) = ''
     set @raza = null
  if trim(@pelaje) = ''
     set @pelaje = null
  if trim(@microchip) = ''
     set @microchip = null

  set @anio_nacimiento   = year(@fecha_nacimiento)
  set @nro_reg_municipal = null

  -- Responsable: si todavía no es ciudadano, se da de alta (clave inicial = CUIL)
  select @id_responsable = id_ciudadano
    from dbo.ciudadanos (nolock)
   where cuil = trim(@cuil_responsable)

  if @id_responsable is null
     begin
       insert into dbo.ciudadanos(apellido, nombre, cuil, clave, correo, telefono, domicilio, habilitado)
       values(upper(trim(@apellido_responsable)),
              upper(trim(@nombre_responsable)),
              trim(@cuil_responsable),
              trim(@cuil_responsable),
              isnull(trim(@correo_responsable), ''),
              nullif(trim(@telefono_responsable), ''),
              nullif(upper(trim(@domicilio_responsable)), ''),
              1)

       set @id_responsable = @@identity
     end

  -- ¿La mascota ya existe en el Registro Único? Primero por microchip
  if @microchip is not null
     select top 1 @nro_reg_municipal = nro_reg_municipal
       from dbo.mascotas (nolock)
      where microchip = @microchip
      order by nro_reg_municipal

  -- Si no tiene microchip (o no se encontró): nombre + año de nacimiento + responsable
  if @nro_reg_municipal is null
     select top 1 @nro_reg_municipal = nro_reg_municipal
       from dbo.mascotas (nolock)
      where upper(trim(nombre)) = upper(trim(@nombre))
        and isnull(año_nacimiento, 0) = isnull(@anio_nacimiento, 0)
        and id_responsable = @id_responsable
      order by nro_reg_municipal

  if @nro_reg_municipal is not null
     begin
       update dbo.mascotas
          set vive      = @vive,
              microchip = isnull(microchip, @microchip)
        where nro_reg_municipal = @nro_reg_municipal

       set nocount off
       return
     end

  -- Mascota nueva
  insert into dbo.mascotas(nombre, sexo, año_nacimiento, microchip, vive, id_responsable, id_refugio)
  values(trim(@nombre),
         upper(@sexo),
         @anio_nacimiento,
         @microchip,
         @vive,
         @id_responsable,
         null)

  set @nro_reg_municipal = @@identity

  -- Especie: se busca por nombre y, si la Municipalidad no la tiene, se agrega
  select @nro_especie = nro_valor_dominio
    from dbo.dominio_rasgos_mascotas (nolock)
   where cod_rasgo         = 'ESP'
     and nom_valor_dominio = trim(@especie)

  if @nro_especie is null
     begin
       select @nro_especie = isnull(max(nro_valor_dominio), 0) + 1
         from dbo.dominio_rasgos_mascotas
        where cod_rasgo = 'ESP'

       insert into dbo.dominio_rasgos_mascotas(cod_rasgo, nro_valor_dominio, nom_valor_dominio)
       values('ESP', @nro_especie, trim(@especie))
     end

  insert into dbo.caracteristicas_mascotas(nro_reg_municipal, cod_rasgo, nro_caracteristica, nro_valor_dominio, valor_caracteristica)
  values(@nro_reg_municipal, 'ESP', 1, @nro_especie, null)

  if @raza is not null
     insert into dbo.caracteristicas_mascotas(nro_reg_municipal, cod_rasgo, nro_caracteristica, nro_valor_dominio, valor_caracteristica)
     values(@nro_reg_municipal, 'RAZ', 1, null, trim(@raza))

  if @pelaje is not null
     insert into dbo.caracteristicas_mascotas(nro_reg_municipal, cod_rasgo, nro_caracteristica, nro_valor_dominio, valor_caracteristica)
     values(@nro_reg_municipal, 'PEL', 1, null, trim(@pelaje))

  set nocount off

end
go

-- declare @nrm integer execute dbo.ins_mascota_veterinaria @nombre='Firulais', @especie='Perro', @raza='Mestizo', @sexo='M', @fecha_nacimiento='2021-03-10', @microchip='900100000000001', @vive=1, @cuil_responsable='27280001112', @apellido_responsable='LOPEZ', @nombre_responsable='CAROLINA', @correo_responsable='carolina.lopez@mail.com', @nro_reg_municipal=@nrm output select @nrm

/* ------------------------------------------
   Procedimiento: ins_atencion_veterinaria
   Registra una atención que mandó una veterinaria.
   Cada fila es un renglón del detalle de la atención. El mismo renglón =
   misma mascota + fecha de atención + tipo + veterinaria + nro de detalle:
   si ya está, se actualiza (por si la veterinaria la corrigió);
   así se puede volver a disparar la integración sin duplicar nada.
   También actualiza si la mascota vive.
   Resultado: N nueva, A actualizada, S sin cambios,
              O otro tipo de atención (no es del programa),
              X el NRM no existe en el Registro Único.
   ------------------------------------------ */
create or alter procedure dbo.ins_atencion_veterinaria
(
 @id_veterinaria			integer,
 @nro_reg_municipal			integer,
 @vive						bit,
 @fecha_atencion			date,
 @cod_tipo_atencion			varchar(3),
 @nro_detalle				smallint,
 @detalle					varchar(4000)	= null,
 @fecha_proxima				date			= null,
 @cuil_profesional			varchar(11),
 @apellido_profesional		varchar(40),
 @nombre_profesional		varchar(100),
 @correo_profesional		varchar(255)	= null,
 @resultado					varchar(1)		output
)
as
begin

  set nocount on

  declare @id_profesional	integer,
          @nro_registro		integer

  if trim(@detalle) = ''
     set @detalle = null

  if not exists (select 1
                   from dbo.mascotas (nolock)
                  where nro_reg_municipal = @nro_reg_municipal)
     begin
       set @resultado = 'X'
       set nocount off
       return
     end

  update dbo.mascotas
     set vive = @vive
   where nro_reg_municipal = @nro_reg_municipal
     and vive <> @vive

  if not exists (select 1
                   from dbo.tipos_atencion_sanitaria (nolock)
                  where cod_tipo_atencion = @cod_tipo_atencion)
     begin
       set @resultado = 'O'
       set nocount off
       return
     end

  -- Profesional: si todavía no es ciudadano, se da de alta (clave inicial = CUIL)
  select @id_profesional = id_ciudadano
    from dbo.ciudadanos (nolock)
   where cuil = trim(@cuil_profesional)

  if @id_profesional is null
     begin
       insert into dbo.ciudadanos(apellido, nombre, cuil, clave, correo, telefono, domicilio, habilitado)
       values(upper(trim(@apellido_profesional)),
              upper(trim(@nombre_profesional)),
              trim(@cuil_profesional),
              trim(@cuil_profesional),
              isnull(trim(@correo_profesional), ''),
              null,
              null,
              1)

       set @id_profesional = @@identity
     end

  if not exists (select 1
                   from dbo.profesionales_veterinarias (nolock)
                  where id_veterinaria = @id_veterinaria
                    and id_profesional = @id_profesional)
     insert into dbo.profesionales_veterinarias(id_veterinaria, id_profesional, baja)
     values(@id_veterinaria, @id_profesional, 0)

  -- ¿Es un detalle que ya estaba registrado?
  -- Misma mascota + fecha + tipo + veterinaria, y el mismo número de renglón
  select @nro_registro = x.nro_registro
    from (select nro_registro,
                 orden = row_number() over (order by nro_registro)
            from dbo.informacion_sanitaria (nolock)
           where nro_reg_municipal = @nro_reg_municipal
             and fecha_atencion    = @fecha_atencion
             and cod_tipo_atencion = @cod_tipo_atencion
             and id_veterinaria    = @id_veterinaria) x
   where x.orden = @nro_detalle

  if @nro_registro is null
     begin
       select @nro_registro = isnull(max(nro_registro), 0) + 1
         from dbo.informacion_sanitaria
        where nro_reg_municipal = @nro_reg_municipal

       insert into dbo.informacion_sanitaria(nro_reg_municipal, nro_registro, fecha_atencion, cod_tipo_atencion, detalle_atencion, fecha_vencimiento, id_veterinaria, id_profesional)
       values(@nro_reg_municipal,
              @nro_registro,
              @fecha_atencion,
              @cod_tipo_atencion,
              trim(@detalle),
              @fecha_proxima,
              @id_veterinaria,
              @id_profesional)

       set @resultado = 'N'
     end
  else if exists (select 1
                    from dbo.informacion_sanitaria (nolock)
                   where nro_reg_municipal = @nro_reg_municipal
                     and nro_registro      = @nro_registro
                     and (isnull(detalle_atencion, '')          <> isnull(trim(@detalle), '')
                      or  isnull(fecha_vencimiento, '19000101') <> isnull(@fecha_proxima, '19000101')
                      or  id_veterinaria                        <> @id_veterinaria
                      or  id_profesional                        <> @id_profesional))
     begin
       update dbo.informacion_sanitaria
          set detalle_atencion  = trim(@detalle),
              fecha_vencimiento = @fecha_proxima,
              id_veterinaria    = @id_veterinaria,
              id_profesional    = @id_profesional
        where nro_reg_municipal = @nro_reg_municipal
          and nro_registro      = @nro_registro

       set @resultado = 'A'
     end
  else
     set @resultado = 'S'

  set nocount off

end
go

-- declare @r varchar(1) execute dbo.ins_atencion_veterinaria @id_veterinaria=1, @nro_reg_municipal=1, @vive=1, @fecha_atencion='2026-10-15', @cod_tipo_atencion='VAC', @nro_detalle=1, @detalle='Vacuna Antirrábica, lote AR-2291', @fecha_proxima='2027-10-15', @cuil_profesional='27250003334', @apellido_profesional='RIOS', @nombre_profesional='LAURA', @resultado=@r output select @r

/* ------------------------------------------
   Procedimiento: ins_log_integracion
   ------------------------------------------ */
create or alter procedure dbo.ins_log_integracion
(
 @proceso			varchar(50),
 @organizacion		varchar(255)	= null,
 @referencia		varchar(100)	= null,
 @detalle			varchar(4000),
 @error				bit
)
as
begin

  set nocount on

  insert into dbo.logs_integraciones(fecha, proceso, organizacion, referencia, detalle, error)
  values(getdate(),
         @proceso,
         @organizacion,
         @referencia,
         left(@detalle, 4000),
         @error)

  set nocount off

end
go

-- execute dbo.ins_log_integracion @proceso='INTEGRACION VETERINARIAS', @organizacion='VETERINARIA SAN ROQUE', @detalle='Connection refused', @error=1

/* ------------------------------------------
   Procedimiento: get_info_sanitaria_ciudadano
   Mascotas de un ciudadano con sus atenciones sanitarias
   (una fila por atención). Lo usa el asistente virtual.
   ------------------------------------------ */
create or alter procedure dbo.get_info_sanitaria_ciudadano
(
 @cuil			varchar(11)
)
as
begin

  select responsable = c.apellido + ', ' + c.nombre,
         nrm              = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre           = m.nombre,
         especie          = d.nom_valor_dominio,
         sexo             = m.sexo,
         anioNacimiento   = m.año_nacimiento,
         vive             = m.vive,
         fechaAtencion    = convert(varchar(10), i.fecha_atencion, 103),
         tipoAtencion     = t.desc_tipo_atencion,
         detalleAtencion  = i.detalle_atencion,
         fechaVencimiento = convert(varchar(10), i.fecha_vencimiento, 103),
         veterinaria      = v.razon_social
    from dbo.ciudadanos c (nolock)
         join dbo.mascotas m (nolock)
           on c.id_ciudadano = m.id_responsable
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.informacion_sanitaria i (nolock)
           on m.nro_reg_municipal = i.nro_reg_municipal
         left join dbo.tipos_atencion_sanitaria t (nolock)
           on i.cod_tipo_atencion = t.cod_tipo_atencion
         left join dbo.veterinarias v (nolock)
           on i.id_veterinaria = v.id_veterinaria
   where c.cuil = @cuil
   order by m.nombre, i.fecha_atencion

end
go

-- execute dbo.get_info_sanitaria_ciudadano @cuil='27280001112'

/* ------------------------------------------
   Procedimiento: get_mascotas_ciudadano
   Mascotas asociadas al perfil del ciudadano (RF20).
   estadoSanitario: tomando la última fecha de atención de cada tipo,
   'Con vencimientos' si alguna ya venció, 'Al día' si no,
   'Sin registros' si la mascota no tiene atenciones.
   ------------------------------------------ */
create or alter procedure dbo.get_mascotas_ciudadano
(
 @cuil			varchar(11)
)
as
begin

  select nroRegMunicipal = m.nro_reg_municipal,
         nrm             = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre          = m.nombre,
         nomEspecie      = iif(m.sexo = 'H', left(d.nom_valor_dominio, len(d.nom_valor_dominio) - 1) + 'a', d.nom_valor_dominio),
         raza            = r.valor_caracteristica,
         sexo            = m.sexo,
         edad            = case
                             when m.año_nacimiento is null then null
                             when year(getdate()) - m.año_nacimiento = 1 then '1 año'
                             else convert(varchar(5), year(getdate()) - m.año_nacimiento) + ' años'
                           end,
         microchip       = m.microchip,
         vive            = m.vive,
         estadoSanitario = case
                             when not exists (select 1
                                                from dbo.informacion_sanitaria i (nolock)
                                               where i.nro_reg_municipal = m.nro_reg_municipal) then 'Sin registros'
                             when exists (select 1
                                            from dbo.informacion_sanitaria i (nolock)
                                           where i.nro_reg_municipal = m.nro_reg_municipal
                                             and i.fecha_vencimiento < convert(date, getdate())
                                             and i.fecha_atencion = (select max(u.fecha_atencion)
                                                                     from dbo.informacion_sanitaria u (nolock)
                                                                    where u.nro_reg_municipal = i.nro_reg_municipal
                                                                      and u.cod_tipo_atencion = i.cod_tipo_atencion)) then 'Con vencimientos'
                             else 'Al día'
                           end
    from dbo.ciudadanos c (nolock)
         join dbo.mascotas m (nolock)
           on c.id_ciudadano = m.id_responsable
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.caracteristicas_mascotas r (nolock)
           on m.nro_reg_municipal = r.nro_reg_municipal
          and r.cod_rasgo         = 'RAZ'
   where c.cuil = @cuil
   order by m.nombre

end
go

-- execute dbo.get_mascotas_ciudadano @cuil='27280001112'

/* ------------------------------------------
   Procedimiento: get_carnet_mascota
   Cabecera del carnet sanitario (RF10). Solo devuelve una fila si
   la mascota es del ciudadano. El código de verificación no se
   guarda: es un hash del NRM, del último registro sanitario y de
   una clave secreta. Cuando entra una atención nueva, el código
   cambia y el anterior deja de ser el vigente.
   ------------------------------------------ */
create or alter procedure dbo.get_carnet_mascota
(
 @cuil					varchar(11),
 @nro_reg_municipal		integer,
 @clave					varchar(100)
)
as
begin

  declare @codigo varchar(64)

  select @codigo = convert(varchar(64), hashbytes('SHA2_256', concat(m.nro_reg_municipal, '|',
                                                                     isnull(max(i.nro_registro), 0), '|',
                                                                     @clave)), 2)
    from dbo.mascotas m (nolock)
         left join dbo.informacion_sanitaria i (nolock)
           on m.nro_reg_municipal = i.nro_reg_municipal
   where m.nro_reg_municipal = @nro_reg_municipal
   group by m.nro_reg_municipal

  select nroRegMunicipal = m.nro_reg_municipal,
         nrm             = 'MUN-' + right('000000' + convert(varchar(10), m.nro_reg_municipal), 6),
         nombre          = m.nombre,
         nomEspecie      = iif(m.sexo = 'H', left(d.nom_valor_dominio, len(d.nom_valor_dominio) - 1) + 'a', d.nom_valor_dominio),
         raza            = r.valor_caracteristica,
         sexo            = m.sexo,
         anioNacimiento  = m.año_nacimiento,
         microchip       = m.microchip,
         propietario     = c.apellido + ', ' + c.nombre,
         cuilPropietario = c.cuil,
         fechaEmision    = convert(varchar(10), getdate(), 103),
         codVerificacion = substring(@codigo, 1, 4) + '-' + substring(@codigo, 5, 4) + '-' + substring(@codigo, 9, 4)
    from dbo.ciudadanos c (nolock)
         join dbo.mascotas m (nolock)
           on c.id_ciudadano = m.id_responsable
         left join dbo.caracteristicas_mascotas e (nolock)
           on m.nro_reg_municipal = e.nro_reg_municipal
          and e.cod_rasgo         = 'ESP'
         left join dbo.dominio_rasgos_mascotas d (nolock)
           on e.cod_rasgo         = d.cod_rasgo
          and e.nro_valor_dominio = d.nro_valor_dominio
         left join dbo.caracteristicas_mascotas r (nolock)
           on m.nro_reg_municipal = r.nro_reg_municipal
          and r.cod_rasgo         = 'RAZ'
   where c.cuil              = @cuil
     and m.nro_reg_municipal = @nro_reg_municipal

end
go

-- execute dbo.get_carnet_mascota @cuil='27280001112', @nro_reg_municipal=1, @clave='clave'

/* ------------------------------------------
   Procedimiento: get_practicas_vigentes
   Todo lo de la última fecha de atención de cada tipo: es la información
   sanitaria vigente que muestra el carnet.
   ------------------------------------------ */
create or alter procedure dbo.get_practicas_vigentes
(
 @nro_reg_municipal		integer
)
as
begin

  select tipoAtencion     = t.desc_tipo_atencion,
         fechaAtencion    = convert(varchar(10), i.fecha_atencion, 103),
         detalleAtencion  = i.detalle_atencion,
         fechaVencimiento = convert(varchar(10), i.fecha_vencimiento, 103),
         vencida          = iif(i.fecha_vencimiento < convert(date, getdate()), 1, 0),
         veterinaria      = v.razon_social,
         profesional      = p.apellido + ', ' + p.nombre
    from dbo.informacion_sanitaria i (nolock)
         join dbo.tipos_atencion_sanitaria t (nolock)
           on i.cod_tipo_atencion = t.cod_tipo_atencion
         join dbo.veterinarias v (nolock)
           on i.id_veterinaria = v.id_veterinaria
         join dbo.ciudadanos p (nolock)
           on i.id_profesional = p.id_ciudadano
   where i.nro_reg_municipal = @nro_reg_municipal
     and i.fecha_atencion    = (select max(u.fecha_atencion)
                                  from dbo.informacion_sanitaria u (nolock)
                                 where u.nro_reg_municipal = i.nro_reg_municipal
                                   and u.cod_tipo_atencion = i.cod_tipo_atencion)
   order by t.desc_tipo_atencion, i.nro_registro

end
go

-- execute dbo.get_practicas_vigentes @nro_reg_municipal=1
