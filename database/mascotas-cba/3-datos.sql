use mascotas_cba
go

/* ------------------------------------------
   Datos iniciales: usuario de refugio
   ------------------------------------------ */
insert into dbo.ciudadanos(apellido, nombre, cuil, clave, correo, telefono, domicilio, habilitado)
values('PEREZ', 'JUAN', '20123456789', '123456', 'juan.perez@ubp.edu.ar', '3515551234', 'AV. DONATO ALVAREZ 380', 1)
go

insert into dbo.refugios(razon_social, correo, telefono, domicilio, habilitacion_municipal, id_responsable)
values('REFUGIO HUELLITAS', 'huellitas@refugio.org', '3515554321', 'CAMINO A SAN CARLOS KM 5', 'HM-0001', 1)
go

/* ------------------------------------------
   Datos iniciales: segundo refugio y horarios de atención
   ------------------------------------------ */
insert into dbo.ciudadanos(apellido, nombre, cuil, clave, correo, telefono, domicilio, habilitado)
values('GOMEZ', 'MARIA', '27301234567', '123456', 'maria.gomez@ubp.edu.ar', '3515559876', 'BV. SAN JUAN 1250', 1)
go

insert into dbo.refugios(razon_social, correo, telefono, domicilio, habilitacion_municipal, id_responsable)
values('REFUGIO COLITAS FELICES', 'colitas@refugio.org', '3515558765', 'AV. RAFAEL NUÑEZ 4200', 'HM-0005', 2)
go

insert into dbo.horarios_refugios(id_refugio, nro_horario, dias, hora_desde, hora_hasta)
values(1, 1, 'Lunes a viernes', '09:00', '17:00'),
      (1, 2, 'Sábados', '10:00', '13:00'),
      (2, 1, 'Martes a domingos', '14:00', '19:00')
go

/* ------------------------------------------
   Datos iniciales: veterinarias adheridas
   ------------------------------------------ */
insert into dbo.veterinarias(razon_social, correo, telefono, domicilio, habilitacion_municipal)
values('VETERINARIA SAN ROQUE', 'contacto@vetsanroque.com.ar', '3514221100', 'AV. COLON 1540', 'HV-0001'),
      ('CLINICA VETERINARIA DEL PARQUE', 'turnos@vetdelparque.com.ar', '3514685500', 'AV. HIPOLITO YRIGOYEN 480', 'HV-0002'),
      ('VETERINARIA HUELLAS', 'info@vethuellas.com.ar', '3514773200', 'AV. RECTA MARTINOLLI 7150', 'HV-0003'),
      ('CENTRO VETERINARIO ALBERDI', 'consultas@vetalberdi.com.ar', '3514809900', 'AV. DUARTE QUIROS 2100', 'HV-0004'),
      ('VETERINARIA LOS ALAMOS', 'info@vetlosalamos.com.ar', '3514551800', 'AV. SABATTINI 3300', 'HV-0005')
go

insert into dbo.configuracion_veterinatarias(id_veterinaria, cod_atributo, valor)
values(1, 'ESTADO', 'A'),
      (1, 'HORARIOS', 'Lunes a viernes de 09:00 a 19:00 · Sábados de 09:00 a 13:00'),
      (1, 'SERVICIOS', 'VAC,DES,CAS'),
      (2, 'ESTADO', 'A'),
      (2, 'HORARIOS', 'Lunes a sábados de 08:30 a 20:00'),
      (2, 'SERVICIOS', 'VAC,DES,EST,CAS'),
      (3, 'ESTADO', 'A'),
      (3, 'HORARIOS', 'Lunes a viernes de 10:00 a 18:00'),
      (3, 'SERVICIOS', 'VAC,DES'),
      (4, 'ESTADO', 'A'),
      (4, 'HORARIOS', 'Todos los días de 00:00 a 24:00'),
      (4, 'SERVICIOS', 'VAC,EST,CAS'),
      (5, 'ESTADO', 'I'),
      (5, 'HORARIOS', 'Lunes a viernes de 09:00 a 13:00'),
      (5, 'SERVICIOS', 'VAC')
go

/* ------------------------------------------
   Datos iniciales: integración con las veterinarias
   Todo lo que hace falta para consumir los servicios de cada
   veterinaria está acá, no en el código:
   - TECNOLOGIA: REST o SOAP (elige el cliente que se usa).
   - URL: dirección base de los servicios de la veterinaria.
   - PARAMETROS: JSON con cómo se llama cada operación del contrato
     en esa veterinaria (ruta REST o servicio + operación SOAP).
   - API_KEY: credencial que la veterinaria le dio a la Municipalidad.
   Las veterinarias 2 (REST) y 4 (SOAP) quedan configuradas pero
   apagadas en la demo, para mostrar la tolerancia a fallos.
   ------------------------------------------ */
insert into dbo.configuracion_veterinatarias(id_veterinaria, cod_atributo, valor)
values(1, 'TECNOLOGIA', 'REST'),
      (1, 'URL', 'http://localhost:8091/api/v1'),
      (1, 'PARAMETROS', '{"mascotasPendientes": "/mascotas/pendientes", "nroRegMunicipal": "/mascotas/nro-reg-municipal", "atenciones": "/atenciones/listado"}'),
      (1, 'API_KEY', 'VET1kR7pQ2mZ9xL4sT8vN3bH6yW1cF5dG0aJ'),
      (2, 'TECNOLOGIA', 'REST'),
      (2, 'URL', 'http://localhost:8092/api/v1'),
      (2, 'PARAMETROS', '{"mascotasPendientes": "/mascotas/pendientes", "nroRegMunicipal": "/mascotas/nro-reg-municipal", "atenciones": "/atenciones/listado"}'),
      (2, 'API_KEY', 'VET2mW4nB8vC1xZ6kL9pQ3rT7yH2sD5fG0aJ'),
      (3, 'TECNOLOGIA', 'SOAP'),
      (3, 'URL', 'http://localhost:8095/services'),
      (3, 'PARAMETROS', '{"mascotasPendientes": {"servicio": "/mascotas", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "MascotasServiceService", "portName": "MascotasServicePort", "operacion": "getMascotasPendientes"},
                         "nroRegMunicipal": {"servicio": "/mascotas", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "MascotasServiceService", "portName": "MascotasServicePort", "operacion": "actNroRegMunicipal"},
                         "atenciones": {"servicio": "/atenciones", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "AtencionesServiceService", "portName": "AtencionesServicePort", "operacion": "getAtenciones"}}'),
      (3, 'API_KEY', 'VET3pL6qR1sT5vW9xZ2bC4nM8kH3jD7fG0aJ'),
      (4, 'TECNOLOGIA', 'SOAP'),
      (4, 'URL', 'http://localhost:8096/services'),
      (4, 'PARAMETROS', '{"mascotasPendientes": {"servicio": "/mascotas", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "MascotasServiceService", "portName": "MascotasServicePort", "operacion": "getMascotasPendientes"},
                         "nroRegMunicipal": {"servicio": "/mascotas", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "MascotasServiceService", "portName": "MascotasServicePort", "operacion": "actNroRegMunicipal"},
                         "atenciones": {"servicio": "/atenciones", "namespace": "http://services.veterinariaws.das.ubp.edu.ar/", "serviceName": "AtencionesServiceService", "portName": "AtencionesServicePort", "operacion": "getAtenciones"}}'),
      (4, 'API_KEY', 'VET4sD2fG6hJ1kL5zX9cV3bN7mQ4wE8rT0aJ')
go
