package ar.edu.ubp.das.mascotasrest.veterinarias.resources;

import ar.edu.ubp.das.mascotasrest.veterinarias.BE.AtencionVeterinariaBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.ConfiguracionVeterinariaBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.LogIntegracionBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.MascotaVeterinariaBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.NroRegMunicipalBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.ResultadoIntegracionBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.TipoAtencionBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.BE.VeterinariaBE;
import ar.edu.ubp.das.mascotasrest.veterinarias.clientes.ClienteVeterinaria;
import ar.edu.ubp.das.mascotasrest.veterinarias.repositories.VeterinariasRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/veterinarias")
public class VeterinariasResource {

    private static final String PROCESO_MASCOTAS = "REGISTRO DE MASCOTAS";
    private static final String PROCESO_ATENCIONES = "ENVIO DE ATENCIONES";

    @Autowired
    private VeterinariasRepository repository;

    // Spring arma este mapa con todas las clases que extienden ClienteVeterinaria:
    // la clave es el nombre del @Component ("REST", "SOAP"), que es el valor de TECNOLOGIA en la base
    @Autowired
    private Map<String, ClienteVeterinaria> clientes;

    @GetMapping("/listado")
    public ResponseEntity<List<VeterinariaBE>> getVeterinarias() {
        return ResponseEntity.ok(repository.getVeterinarias());
    }

    @GetMapping("/servicios")
    public ResponseEntity<List<TipoAtencionBE>> getServicios() {
        return ResponseEntity.ok(repository.getServicios());
    }


    @PostMapping("/integracion/mascotas")
    public ResponseEntity<List<ResultadoIntegracionBE>> registrarMascotas() {
        List<ResultadoIntegracionBE> resultados = new ArrayList<>();
        for (ConfiguracionVeterinariaBE veterinaria : repository.getConfiguraciones()) {
            ResultadoIntegracionBE resultado = nuevoResultado(veterinaria);
            ClienteVeterinaria cliente = getCliente(PROCESO_MASCOTAS, veterinaria, resultado);
            if (cliente != null) {
                try {
                    registrarMascotas(veterinaria, cliente, resultado);
                    resultado.setEstado(resultado.getErrores().isEmpty() ? "OK" : "CON ERRORES");
                }
                catch (Exception e) {
                    registrarError(PROCESO_MASCOTAS, veterinaria, resultado, null,
                            "No se pudo comunicar con la veterinaria: " + getMensaje(e));
                    resultado.setEstado("NO DISPONIBLE");
                }
                registrarLog(PROCESO_MASCOTAS, veterinaria, null,
                        "Mascotas informadas: " + resultado.getMascotasInformadas() +
                                ". Errores: " + resultado.getErrores().size() + ".", false);
            }
            resultados.add(resultado);
        }
        return ResponseEntity.ok(resultados);
    }

    @PostMapping("/integracion/atenciones")
    public ResponseEntity<List<ResultadoIntegracionBE>> enviarAtenciones() {
        List<ResultadoIntegracionBE> resultados = new ArrayList<>();
        for (ConfiguracionVeterinariaBE veterinaria : repository.getConfiguraciones()) {
            ResultadoIntegracionBE resultado = nuevoResultado(veterinaria);
            ClienteVeterinaria cliente = getCliente(PROCESO_ATENCIONES, veterinaria, resultado);
            if (cliente != null) {
                try {
                    registrarAtenciones(veterinaria, cliente, resultado);
                    resultado.setEstado(resultado.getErrores().isEmpty() ? "OK" : "CON ERRORES");
                }
                catch (Exception e) {
                    registrarError(PROCESO_ATENCIONES, veterinaria, resultado, null,
                            "No se pudo comunicar con la veterinaria: " + getMensaje(e));
                    resultado.setEstado("NO DISPONIBLE");
                }
                registrarLog(PROCESO_ATENCIONES, veterinaria, null,
                        "Atenciones nuevas: " + resultado.getAtencionesNuevas() +
                                ". Atenciones actualizadas: " + resultado.getAtencionesActualizadas() +
                                ". Errores: " + resultado.getErrores().size() + ".", false);
            }
            resultados.add(resultado);
        }
        return ResponseEntity.ok(resultados);
    }

    private ResultadoIntegracionBE nuevoResultado(ConfiguracionVeterinariaBE veterinaria) {
        ResultadoIntegracionBE resultado = new ResultadoIntegracionBE();
        resultado.setIdVeterinaria(veterinaria.getIdVeterinaria());
        resultado.setRazonSocial(veterinaria.getRazonSocial());
        resultado.setTecnologia(veterinaria.getTecnologia());
        resultado.setErrores(new ArrayList<>());
        return resultado;
    }
    private ClienteVeterinaria getCliente(String proceso, ConfiguracionVeterinariaBE veterinaria,
                                          ResultadoIntegracionBE resultado) {
        ClienteVeterinaria cliente = veterinaria.getTecnologia() == null ? null
                : clientes.get(veterinaria.getTecnologia());
        if (cliente == null || vacio(veterinaria.getUrl()) || vacio(veterinaria.getParametros())
                || vacio(veterinaria.getApiKey())) {
            registrarError(proceso, veterinaria, resultado, null,
                    "La veterinaria no tiene bien configurada la integración.");
            resultado.setEstado("NO DISPONIBLE");
            return null;
        }
        return cliente;
    }

    private void registrarMascotas(ConfiguracionVeterinariaBE veterinaria, ClienteVeterinaria cliente, ResultadoIntegracionBE resultado) {
        for (MascotaVeterinariaBE mascota : cliente.getMascotasPendientes(veterinaria)) {
            String referencia = "Mascota " + mascota.getIdInterno() + " (" + mascota.getNombre() + ")";
            try {
                if (vacio(mascota.getIdInterno()) ||
                    vacio(mascota.getNombre()) ||
                    vacio(mascota.getEspecie()) ||
                    vacio(mascota.getSexo()) ||
                    vacio(mascota.getCuilResponsable()) ||
                    vacio(mascota.getApellidoResponsable()) ||
                    vacio(mascota.getNombreResponsable())) {
                    registrarError(PROCESO_MASCOTAS, veterinaria, resultado, referencia, "Faltan datos obligatorios de la mascota o de su responsable.");
                    continue;
                }

                NroRegMunicipalBE nroRegMunicipal = new NroRegMunicipalBE();
                nroRegMunicipal.setIdInterno(mascota.getIdInterno());
                nroRegMunicipal.setNroRegMunicipal(repository.insertarMascota(mascota));

                cliente.actNroRegMunicipal(veterinaria, nroRegMunicipal);
                resultado.setMascotasInformadas(resultado.getMascotasInformadas() + 1);
            }
            catch (Exception e) {
                registrarError(PROCESO_MASCOTAS, veterinaria, resultado, referencia, getMensaje(e));
            }
        }
    }

    private void registrarAtenciones(ConfiguracionVeterinariaBE veterinaria, ClienteVeterinaria cliente, ResultadoIntegracionBE resultado) {
        for (AtencionVeterinariaBE atencion : cliente.getAtenciones(veterinaria)) {
            String referencia = "Atención NRM " + atencion.getNroRegMunicipal() + " del " + atencion.getFechaAtencion() + " (" + atencion.getCodTipoAtencion() + " " + atencion.getNroDetalle() + ")";
            try {
                if (atencion.getNroRegMunicipal() <= 0 ||
                    vacio(atencion.getFechaAtencion()) ||
                    vacio(atencion.getCodTipoAtencion()) ||
                    vacio(atencion.getCuilProfesional()) ||
                    vacio(atencion.getApellidoProfesional()) ||
                    vacio(atencion.getNombreProfesional())) {
                    registrarError(PROCESO_ATENCIONES, veterinaria, resultado, referencia, "Faltan datos obligatorios de la atención o del profesional.");
                    continue;
                }

                atencion.setIdVeterinaria(veterinaria.getIdVeterinaria());

                switch (repository.insertarAtencion(atencion)) {
                    case "N" -> resultado.setAtencionesNuevas(resultado.getAtencionesNuevas() + 1);
                    case "A" -> resultado.setAtencionesActualizadas(resultado.getAtencionesActualizadas() + 1);
                    case "X" -> registrarError(PROCESO_ATENCIONES, veterinaria, resultado, referencia, "El NRM no existe en el Registro Único.");
                    default -> { }
                }
            }
            catch (Exception e) {
                registrarError(PROCESO_ATENCIONES, veterinaria, resultado, referencia, getMensaje(e));
            }
        }
    }

    private void registrarError(String proceso, ConfiguracionVeterinariaBE veterinaria, ResultadoIntegracionBE resultado, String referencia, String detalle) {
        resultado.getErrores().add(referencia == null ? detalle : referencia + ": " + detalle);
        registrarLog(proceso, veterinaria, referencia, detalle, true);
    }

    private void registrarLog(String proceso, ConfiguracionVeterinariaBE veterinaria, String referencia, String detalle, boolean error) {
        LogIntegracionBE log = new LogIntegracionBE();
        log.setProceso(proceso);
        log.setOrganizacion(veterinaria.getRazonSocial());
        log.setReferencia(referencia);
        log.setDetalle(detalle);
        log.setError(error);
        repository.insertarLog(log);
    }

    private String getMensaje(Exception e) {
        Throwable causa = e;
        while (causa.getCause() != null) {
            causa = causa.getCause();
        }
        return causa.getMessage() == null ? causa.getClass().getSimpleName() : causa.getMessage();
    }

    private boolean vacio(String valor) {
        return valor == null || valor.isBlank();
    }

}
