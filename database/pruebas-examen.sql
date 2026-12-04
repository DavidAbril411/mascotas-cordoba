use veterinaria_1
go
update dbo.mascotas set vive = 0 where id_mascota = 2 -- Michi
go


use veterinaria_3
go
declare @nro smallint = (select isnull(max(nro_atencion), 0) + 1
from dbo.atencion_sanitaria where id_mascota = 1)
insert into dbo.atencion_sanitaria values(1, @nro, 3, convert(date, getdate()), null, null)
insert into dbo.detalle_atencion_sanitaria
values(1, @nro, 'VAC', 1, 'SEX', 'SX-777', dateadd(year, 1, convert(date, getdate())), null, null),
(1, @nro, 'DES', 1, null, null, null, 'Antiparasitario interno', null)
go


use veterinaria_2
go
declare @id_persona integer, @id_mascota integer
insert into dbo.personas(apellido, nombre, tipo_documento, nro_documento, correo, telefono,
domicilio)
values('MORENO', 'JULIAN', 'CUIL', '20350007778', 'julian.moreno@mail.com', '3515550404', 'AV. COLON
500')
set @id_persona = @@identity
insert into dbo.mascotas(nombre, cod_especie, id_raza, sexo, fecha_nacimiento, color, pelaje,
microchip, vive, nro_reg_municipal)
values('Coco', 'CON', 1, 'M', '2025-01-10', 'Blanco', 'Largo', null, 1, null)
set @id_mascota = @@identity
insert into dbo.responsables_mascotas values(@id_mascota, @id_persona, convert(date, getdate()),
null, null, 1)
insert into dbo.atencion_sanitaria values(@id_mascota, 1, 2, convert(date, getdate()), null, null)
insert into dbo.detalle_atencion_sanitaria
values(@id_mascota, 1, 'DES', 1, null, null, null, 'Antiparasitario interno', null)
go



use veterinaria_1
go
insert into dbo.mascotas(nombre, cod_especie, id_raza, sexo, fecha_nacimiento, color, pelaje,
microchip, vive, nro_reg_municipal)
values('Manchita', 'GAT', 1, 'H', '2015-04-04', 'Tricolor', 'Corto', null, 0, null)
go


use veterinaria_1
go
update dbo.detalle_atencion_sanitaria
set lote_vacuna = 'AR-0000'
where id_mascota = 1 and nro_atencion = 1 and cod_tipo_atencion = 'VAC' and nro_detalle = 1 --Firulais, antirrábica
go


select top 20 * from mascotas_cba.dbo.logs_integraciones order by nro_log desc
select * from mascotas_cba.dbo.mascotas order by nro_reg_municipal
select * from mascotas_cba.dbo.informacion_sanitaria order by nro_reg_municipal, nro_registro