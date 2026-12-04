# mascotas-rest

Backend REST de Mascotas Córdoba: **RF15 – Autenticar usuarios** (perfil Refugio), registro de refugios, **RF13 – Gestionar publicaciones de adopción**, las consultas públicas del portal, **RF17 – Consultar veterinarias adheridas** y **RF18 – Consultar refugios adheridos**, y la **integración con las veterinarias** (**RF06 – Registrar mascotas** y **RF09 – Registrar información sanitaria**).

## Base de datos

Crear la base `mascotas_cba` y ejecutar, en este orden, `database/mascotas-cba/1-tablas.sql`, `2-procedimientos.sql` y `3-datos.sql`. Crean todas las tablas del modelo lógico de la municipalidad, los procedimientos almacenados, las especies (Perro y Gato en `dominio_rasgos_mascotas`) y un usuario de prueba:

- CUIL `20123456789`, clave `123456` (refugio *REFUGIO HUELLITAS*).
- CUIL `27301234567`, clave `123456` (refugio *REFUGIO COLITAS FELICES*).

También carga los horarios de atención de los dos refugios y cinco veterinarias de prueba (cuatro activas y una inactiva, que no aparece en el portal). Las cuatro activas traen la configuración de la integración: la 1 y la 2 por REST, la 3 y la 4 por SOAP.

Los scripts no tienen `drop`: `1-tablas.sql` se corre una vez con la base vacía y `2-procedimientos.sql` (`create or alter`) se puede volver a correr sin perder datos. Para empezar de cero, borrar la base a mano y crearla de nuevo (y también las de las veterinarias, que ya tienen guardado el NRM).

### Lo que se agrega al modelo lógico

- Tabla `horarios_refugios` (`id_refugio`, `nro_horario`, `dias`, `hora_desde`, `hora_hasta`): RF18 pide los horarios de atención de cada refugio y `refugios` no tiene dónde guardarlos.
- Tabla `logs_integraciones` (`nro_log`, `fecha`, `proceso`, `organizacion`, `referencia`, `detalle`, `error`): el "guardar log" del diagrama de la integración (RNF06 y RNF08). Las tablas del modelo no se modifican.
- Tres atributos en `atributos_sistema`, que se cargan por veterinaria en `configuracion_veterinatarias`: `ESTADO` (`A` activa, `I` inactiva), `HORARIOS` (texto) y `SERVICIOS` (códigos de `tipos_atencion_sanitaria` separados por coma, por ejemplo `VAC,DES,CAS`).
- Un refugio está habilitado si su responsable tiene `ciudadanos.habilitado = 1`, que es lo mismo que mira el login.

Para la instancia de test de Docker, crear también `mascotas_cba_test` (cambiar el `use` de la primera línea de los tres scripts).

## Ejecutar desde IntelliJ

Todas las variables de `application.properties` tienen un valor por defecto (`localhost:1433`, base `mascotas_cba`, usuario `sa`, clave `Pyxis.2026`), así que alcanza con darle Run a `MascotasRestApplication`: no hace falta configurar variables de entorno.

## Ejecutar con Docker

```
mvn clean package
docker compose up --build
```

- `app-dev`: http://localhost:8085/api/v1 (base `mascotas_cba`)
- `app-test`: http://localhost:8086/api/v1 (base `mascotas_cba_test`)

Los contenedores se conectan al SQL Server de la PC mediante `host.docker.internal`.

Ojo con la integración: las URL de las veterinarias están en la base (`configuracion_veterinatarias`) con `localhost`, que es lo que sirve desde IntelliJ. Si `mascotas-rest` corre en Docker, `localhost` es el propio contenedor: hay que cambiar esas URL a `host.docker.internal` (es un `update` en la base, no se toca el código).

## Endpoints

Todas las llamadas llevan el header `X-API-Key` (valor en `security.api-key` de `application.properties`, variable `API_KEY`).

Las de `/veterinarias` (incluida la integración) y las consultas de `/refugios` son públicas: sólo piden la API Key (`JwtFilter.shouldNotFilter` las deja pasar sin token).

Las de `/publicaciones` llevan además `Authorization: Bearer <token>`, con el JWT que devuelve el login (`config/JwtFilter`). El token guarda el CUIL y el `idRefugio` del usuario; el filtro los deja en el request dentro de un `UsuarioBE` (atributo `usuario`) y cada método lo recibe con `@RequestAttribute UsuarioBE usuario`, así cada refugio sólo ve y modifica sus publicaciones. Clave y duración en `security.jwt-secret` (`JWT_SECRET`) y `security.jwt-expiration` (`JWT_EXPIRATION`, en milisegundos; por defecto 8 horas). Sin token o con un token vencido responde 401 con el mensaje en el cuerpo.

| Método | URI | Body | Respuesta |
|---|---|---|---|
| POST | `/sesiones` | `{"cuil": "20123456789", "clave": "123456"}` | 200 con el usuario, su refugio (`idRefugio` = 0 si es un ciudadano sin refugio) y el `token` · 401 con el mensaje si las credenciales no son válidas |
| POST | `/refugios` | ver ejemplo | 200 con el `idRefugio` · 400 con el mensaje si faltan datos o el CUIL ya está registrado |
| GET | `/mascotas/listado` | (con `Authorization: Bearer`) | 200 con las mascotas del ciudadano: `nroRegMunicipal`, `nrm`, `nombre`, `nomEspecie`, `raza`, `sexo`, `edad`, `microchip`, `vive` y `estadoSanitario` (`Al día`, `Con vencimientos` o `Sin registros`) |
| GET | `/mascotas/{nroRegMunicipal}/carnet` | (con `Authorization: Bearer`) | 200 con el carnet: datos de la mascota y del propietario, `fechaEmision`, `codVerificacion`, `practicas` (todo lo de la última fecha de atención de cada tipo) e `imagen` (PNG en base64) · 404 si la mascota no es del ciudadano |
| POST | `/asistente/consulta` | `{"consulta": "¿Qué vacunas tiene mi perro?", "idConversacion": null}` (con `Authorization: Bearer`) | 200 con `{"respuesta": "...", "idConversacion": "..."}` (el front manda ese id en las preguntas siguientes para seguir la conversación) · 400 si la consulta está vacía · 503 si el proveedor de IA no responde |
| GET | `/veterinarias/listado` | | 200 con las veterinarias activas: `idVeterinaria`, `razonSocial`, `domicilio`, `telefono`, `correo`, `horarios` y `servicios` (nombres separados por coma) |
| GET | `/veterinarias/servicios` | | 200 con `[{"codigo": "VAC", "nombre": "Vacunación"}, …]` (combo del filtro) |
| POST | `/veterinarias/integracion/mascotas` | | 200 con el resultado de cada veterinaria activa (ver [Integración con las veterinarias](#integración-con-las-veterinarias-rf06-y-rf09)) |
| POST | `/veterinarias/integracion/atenciones` | | 200 con el resultado de cada veterinaria activa |
| GET | `/refugios/listado` | | 200 con los refugios habilitados: `idRefugio`, `razonSocial`, `domicilio`, `telefono`, `correo`, `horarios` y `cantPublicaciones` (publicaciones activas) |
| GET | `/refugios/{idRefugio}` | | 200 con los datos del refugio · 404 con el mensaje si no existe o no está habilitado |
| GET | `/refugios/{idRefugio}/publicaciones` | | 200 con las publicaciones **activas** del refugio (las pausadas y finalizadas no se ven en el portal) |
| GET | `/publicaciones/especies` | | 200 con `[{"codigo": 1, "nombre": "Perro"}, …]` |
| GET | `/publicaciones/listado` | | 200 con las publicaciones del refugio del token |
| POST | `/publicaciones/publicacion` | ver ejemplo | 200 con el `nroPublicacion` · 400 si faltan datos |
| POST | `/publicaciones/publicacion/estado` | `{"nroPublicacion": 1, "estadoPublicacion": "P"}` | 200 · 400 si el estado no es `A` (Activa), `P` (Pausada) o `F` (Finalizada). Una publicación finalizada no cambia más |

Ejemplo de alta de publicación (`foto` es la imagen en base64 como data URL):

```json
{
  "nombre": "Manchita",
  "codEspecie": 1,
  "sexo": "H",
  "anioNacimiento": 2024,
  "raza": "Mestizo",
  "caracteristicasMascota": "Es muy cariñosa y tranquila.",
  "condicionAdopcion": "Se requiere entrevista previa.",
  "foto": "data:image/jpeg;base64,/9j/4AAQ..."
}
```

Cada alta crea la mascota (`mascotas`, con el refugio y el año de nacimiento; el listado devuelve la edad calculada), su especie y raza (`caracteristicas_mascotas`) y la publicación (`publicaciones_adopcion`, estado `A`) en un solo procedimiento, `dbo.ins_publicacion`.

Ejemplo de registro:

```json
{
  "razonSocial": "Refugio Patitas",
  "correo": "patitas@refugio.org",
  "telefono": "3515550000",
  "domicilio": "Calle 1 123",
  "habilitacionMunicipal": "HM-0002",
  "responsable": {
    "apellido": "Gomez",
    "nombre": "Ana",
    "cuil": "27234567894",
    "clave": "clave123",
    "correo": "ana@mail.com",
    "telefono": "3515551111",
    "domicilio": "Calle 2 456"
  }
}
```

Respuesta del login:

```json
{
  "idCiudadano": 1,
  "apellido": "PEREZ",
  "nombre": "JUAN",
  "cuil": "20123456789",
  "correo": "juan.perez@ubp.edu.ar",
  "idRefugio": 1,
  "razonSocial": "REFUGIO HUELLITAS",
  "token": "eyJhbGciOiJIUzI1NiJ9..."
}
```

El login valida las credenciales con `dbo.get_usuario` y firma el JWT en `config/JwtUtil` (librería `jjwt`). El frontend Angular guarda este usuario en el `sessionStorage` del navegador (`SesionService`): la sesión se mantiene aunque se recargue la página y se pierde al cerrar la pestaña, y su interceptor manda el token en cada llamada.

### Consultas públicas del portal (RF17 y RF18)

| Clase | Método | Procedimiento |
|---|---|---|
| `VeterinariasResource` → `VeterinariasRepository` | `getVeterinarias()` | `dbo.get_veterinarias`: veterinarias con `ESTADO = 'A'`; arma `servicios` con los nombres de `tipos_atencion_sanitaria` |
| | `getServicios()` | `dbo.get_tipos_atencion` |
| `RefugiosResource` → `RefugiosRepository` | `getRefugios()` | `dbo.get_refugios` |
| | `getRefugio(RefugioBE refugio)` | `dbo.get_refugios @id_refugio` (el mismo procedimiento, con el filtro opcional) |
| | `getPublicacionesActivas(RefugioBE refugio)` | `dbo.get_publicaciones_activas @id_refugio` |

BE nuevos: `VeterinariaBE`, `TipoAtencionBE` y `RefugioBE`. Las publicaciones del refugio usan el `PublicacionBE` que ya existía. Son sólo lecturas, así que no llevan `@Transactional`.

Ejemplo de `GET /refugios/1`:

```json
{
  "idRefugio": 1,
  "razonSocial": "REFUGIO HUELLITAS",
  "domicilio": "CAMINO A SAN CARLOS KM 5",
  "telefono": "3515554321",
  "correo": "huellitas@refugio.org",
  "horarios": "Lunes a viernes de 09:00 a 17:00 · Sábados de 10:00 a 13:00",
  "cantPublicaciones": 2
}
```

## Mis mascotas y carnet sanitario (RF20, RF10 y RF11)

Código en el paquete `mascotas` (`BE`, `repositories`, `resources`, `utils`). Las mascotas salen de `mascotas.id_responsable` (las cargan las veterinarias con la integración).

- `dbo.get_mascotas_ciudadano`: listado con el estado sanitario (mira la última atención de cada tipo: si alguna venció, `Con vencimientos`).
- `dbo.get_carnet_mascota`: cabecera del carnet; solo trae la fila si la mascota es del ciudadano del token. El **código de verificación** no se guarda: es un hash SHA-256 del NRM, del último registro sanitario y de una clave secreta (`security.carnet-secret`, variable `CARNET_SECRET`). Cuando entra una atención nueva el código cambia, así que un carnet viejo deja de ser el vigente.
- `dbo.get_practicas_vigentes`: última atención de cada tipo, con su vencimiento, veterinaria y profesional.
- `utils/CarnetImagen`: dibuja el carnet como PNG con Java estándar (`java.awt` + `ImageIO`, sin librerías) y lo devuelve en base64, como las fotos de las publicaciones. La imagen de Tomcat ya trae las fuentes que hacen falta.

Falta la validación del carnet por terceros (servicio SOAP `ValidarCarnet`, RF11).

## Asistente virtual (RF21)

Buscador del home: `POST /asistente/consulta`, con JWT. Cada consulta es independiente (no se guarda historial). Código en el paquete `asistente` (`BE`, `repositories`, `resources`, `services`), con la estructura del ejemplo de IA de la profe (`planificador-back`):

- `services/AsistenteService` (abstracta, como `PlanificadorService`): arma la respuesta en dos pasos ReAct. Primero el modelo razona (THOUGHT) y elige herramientas (ACTION, tool calling); después el backend las ejecuta contra la base con el usuario del token (OBSERVATION) y se le pide al modelo la respuesta final con esos datos.
- `services/OpenRouterService` (`@Service("OpenRouterService")`, copia de `OllamaService` con `RestClient` + Gson): llama a `POST {base-url}/chat/completions` de OpenRouter. Para cambiar de proveedor se agrega otra subclase y se cambia el `@Qualifier` del Resource.
- Herramientas: `consultar_mis_mascotas` (`dbo.get_info_sanitaria_ciudadano`, mascotas del usuario con sus vacunas y atenciones) y `consultar_veterinarias` (`dbo.get_veterinarias`). No tienen parámetros: de quién son los datos sale del token, nunca del modelo.
- Solo responde temas de animales; si la pregunta es de otro tema dice que no puede ayudar. Sin sesión, el portal no llama al servicio y avisa que hay que iniciar sesión.

Configuración (`application.properties`): `openrouter.api-key` (variable `OPENROUTER_API_KEY`, **no se escribe en el repo**: en IntelliJ va en *Run > Edit Configurations > Environment variables*), `openrouter.model` (`OPENROUTER_MODEL`, por defecto `deepseek/deepseek-chat-v3.1`; tiene que ser un modelo con soporte de *tools*) y `openrouter.base-url` (`OPENROUTER_BASE_URL`).

Prueba que pidió la profe: iniciar sesión con el dueño de una mascota que cargó una veterinaria (con la integración, la clave inicial del ciudadano es su CUIL; p. ej. `27280001112`), preguntar "¿Qué vacunas tiene mi perro?", cambiar la vacuna en `informacion_sanitaria` (o en la base de la veterinaria y volver a correr la integración) y preguntar de nuevo: la respuesta cambia.

## CORS

`config/CorsConfig.java` es el de la profe (`personas-rest`), con `X-API-Key` agregado a los headers permitidos para que el portal Angular (puertos 4200 y 4201) pueda mandar la API Key. `Authorization`, que usa el JWT, ya venía en el de la profe.

## Integración con las veterinarias (RF06 y RF09)

Son dos procesos independientes (sólo API Key; se disparan desde Postman), pensados para correr en horarios distintos. Los dos recorren las veterinarias activas.

`POST /veterinarias/integracion/mascotas` (proceso `REGISTRO DE MASCOTAS` en el log), con cada veterinaria:

1. Le pide las **mascotas pendientes** (las que todavía no tienen NRM).
2. Registra cada mascota en el Registro Único con `dbo.ins_mascota_veterinaria`: si ya existe (mismo microchip, o mismo nombre + año de nacimiento + responsable) recupera su NRM; si no, la da de alta con su responsable (si no era ciudadano), especie, raza y pelaje.
3. Le **informa el NRM** a la veterinaria.

`POST /veterinarias/integracion/atenciones` (proceso `ENVIO DE ATENCIONES`), con cada veterinaria:

1. Le pide las **atenciones** (información sanitaria) de sus mascotas con NRM: una fila por cada renglón del detalle (cada vacuna, desparasitación o intervención por separado, con su `nroDetalle`).
2. Registra cada una con `dbo.ins_atencion_veterinaria`.

### Nada fijo en el código

Todo lo que hace falta para hablar con una veterinaria está en `configuracion_veterinatarias` (atributos del modelo lógico):

| Atributo | Ejemplo REST (veterinaria 1) | Ejemplo SOAP (veterinaria 3) |
|---|---|---|
| `TECNOLOGIA` | `REST` | `SOAP` |
| `URL` | `http://localhost:8091/api/v1` | `http://localhost:8095/services` |
| `PARAMETROS` | `{"mascotasPendientes": "/mascotas/pendientes", "nroRegMunicipal": "/mascotas/nro-reg-municipal", "atenciones": "/atenciones/listado"}` | por cada operación: `servicio`, `namespace`, `serviceName`, `portName` y `operacion` (el JSON que usa `SOAPClient.fromConfig`) |
| `API_KEY` | credencial que la veterinaria le dio a la Municipalidad | ídem |

`dbo.get_veterinarias_integracion` devuelve esa configuración en un `ConfiguracionVeterinariaBE`. El código sólo conoce las tres operaciones del contrato (`ClienteVeterinaria`, clase abstracta) y hay una implementación por tecnología:

- `ClienteRest` (`@Component("REST")`): usa `Httpful` y llama **siempre por POST** a `URL + ruta`, con el header `X-API-Key`.
- `ClienteSoap` (`@Component("SOAP")`): usa `SOAPClient.fromConfig(...)` con el JSON de la operación; la API Key viaja en el header SOAP `apiKey`.

Spring junta los dos en un `Map<String, ClienteVeterinaria>` cuyas claves son los nombres de los `@Component`, y `VeterinariasResource` elige el cliente con el valor de `TECNOLOGIA`. Para sumar una veterinaria alcanza con `insert` en `veterinarias` y `configuracion_veterinatarias`; para sumar otra tecnología, una clase nueva que extienda `ClienteVeterinaria`.

`Httpful` y `SOAPClient` (paquete `utils`) son los de la profe (`05-consumo-de-servicios`) sin cambios. Las versiones de Jersey y JAXB las maneja Spring Boot 4; `jaxws-rt` va en 4.0.3 porque la 3.0.0 del ejemplo es de Jakarta EE 9.

### Tolerancia a fallos

- Si una veterinaria no responde (caída, URL o API Key incorrecta), se guarda el error en `logs_integraciones` y se sigue con la próxima.
- Si falla una mascota o una atención, se guarda el error con la referencia y se sigue con la siguiente.
- Cada mascota y cada atención se registra en su propia transacción (`@Transactional` en `insertarMascota` e `insertarAtencion` del Repository): un error en la mascota 30 no deshace las 29 anteriores.
- Se puede disparar las veces que haga falta. Una mascota que ya está no se duplica (y se le vuelve a informar el NRM si la veterinaria no lo recibió). **El mismo renglón es la misma mascota + fecha de atención + tipo + veterinaria + `nroDetalle`** (como `informacion_sanitaria` no se modifica, el renglón se reconoce por el orden en que llegó): si llega de nuevo y cambió algo (por ejemplo la veterinaria corrigió la vacuna) se actualiza; si no cambió, no se toca.
- Cada atención trae si la mascota **vive**, y se actualiza en `mascotas.vive`.

Respuesta de `/veterinarias/integracion/atenciones` (con la veterinaria 2 caída):

```json
[
  {
    "idVeterinaria": 1,
    "razonSocial": "VETERINARIA SAN ROQUE",
    "tecnologia": "REST",
    "estado": "OK",
    "mascotasInformadas": 0,
    "atencionesNuevas": 3,
    "atencionesActualizadas": 0,
    "errores": []
  },
  {
    "idVeterinaria": 2,
    "razonSocial": "CLINICA VETERINARIA DEL PARQUE",
    "tecnologia": "REST",
    "estado": "NO DISPONIBLE",
    "mascotasInformadas": 0,
    "atencionesNuevas": 0,
    "atencionesActualizadas": 0,
    "errores": ["No se pudo comunicar con la veterinaria: Connection refused"]
  }
]
```

`estado`: `OK`, `CON ERRORES` (respondió pero falló alguna mascota o atención) o `NO DISPONIBLE`.

### Lo que queda en la base

| Dato que manda la veterinaria | Dónde queda |
|---|---|
| Mascota | `mascotas` (`año_nacimiento` sale de la fecha de nacimiento, `vive`, `microchip`, `id_responsable`) + `caracteristicas_mascotas` (`ESP`, `RAZ`, `PEL`). Una especie que la Municipalidad no tenía se agrega a `dominio_rasgos_mascotas` |
| Responsable y profesional | `ciudadanos` (si no existían, con clave inicial = su CUIL); el profesional también en `profesionales_veterinarias` |
| Atención | `informacion_sanitaria`: un registro por renglón: `detalle_atencion` por ejemplo `Vacuna Antirrábica, lote AR-2291` o `Ovariohisterectomía. Reposo 10 días`, y `fecha_vencimiento` = próxima vacuna o próxima atención. Los tipos que no son del programa (consulta clínica, cirugía) no se registran, pero sí actualizan si la mascota vive |
| Errores y resumen de cada corrida | `logs_integraciones` |

El contrato de las veterinarias está en `backend/veterinaria-rest/README.md`.
