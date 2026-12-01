package ar.edu.ubp.das.mascotasrest.asistente.services;

import ar.edu.ubp.das.mascotasrest.BE.UsuarioBE;
import ar.edu.ubp.das.mascotasrest.asistente.BE.ConsultaBE;
import ar.edu.ubp.das.mascotasrest.asistente.BE.InfoSanitariaBE;
import ar.edu.ubp.das.mascotasrest.asistente.BE.RespuestaBE;
import ar.edu.ubp.das.mascotasrest.asistente.repositories.AsistenteRepository;
import ar.edu.ubp.das.mascotasrest.veterinarias.repositories.VeterinariasRepository;
import com.google.gson.Gson;
import org.springframework.beans.factory.annotation.Autowired;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

public abstract class AsistenteService {

    @Autowired
    private AsistenteRepository asistenteRepository;

    @Autowired
    private VeterinariasRepository veterinariasRepository;

    protected final String model;
    protected final Gson gson;

    protected static final String INSTRUCTIONS_FINAL = """
        Eres el asistente virtual de Mascotas Córdoba, el portal del Programa Municipal de Bienestar Animal de la Municipalidad de Córdoba.
        Tu tarea es responder la consulta del usuario.

        REGLAS IMPORTANTES:
        - Solo respondes consultas sobre animales y mascotas. Si la consulta trata de otro tema, responde únicamente que solo puedes ayudar con consultas sobre mascotas.
        - Para los datos de las mascotas del usuario y de las veterinarias usa SOLO la información obtenida de la base que viene con la consulta. Nunca inventes mascotas, vacunas, fechas ni veterinarias.
        - Si la información dice que el usuario no tiene mascotas registradas, díselo.
        - Usa la fecha de hoy para decir qué vacunas o tratamientos están vencidos o por vencer.
        - Responde en español, en texto plano (sin Markdown), en no más de 120 palabras.
        """;

    protected static final String INPUT_FINAL_TEMPLATE = """
        Fecha de hoy: %s
        Consulta: %s
        Información obtenida de la base:
        %s
        """;

    protected AsistenteService(String model) {
        this.model = model;
        this.gson = new Gson();
    }

    public RespuestaBE responder(ConsultaBE consulta, UsuarioBE usuario) {
        // THOUGHT + ACTION: el modelo decide qué herramientas necesita
        List<String> herramientas = elegirHerramientas(consulta.getConsulta());

        // OBSERVATION: se ejecutan contra la base, siempre con el usuario que inició sesión
        StringBuilder observaciones = new StringBuilder();
        for (String herramienta : herramientas) {
            observaciones.append(herramienta)
                         .append(": ")
                         .append(ejecutarHerramienta(herramienta, usuario))
                         .append("\n");
        }
        if (observaciones.isEmpty()) {
            observaciones.append("No hizo falta consultar la base.");
        }

        String inputFinal = INPUT_FINAL_TEMPLATE.formatted(
                LocalDate.now().format(DateTimeFormatter.ofPattern("dd/MM/yyyy")),
                consulta.getConsulta(),
                observaciones);

        RespuestaBE respuesta = new RespuestaBE();
        respuesta.setRespuesta(generarRespuestaFinal(inputFinal));
        return respuesta;
    }

    protected String ejecutarHerramienta(String herramienta, UsuarioBE usuario) {
        switch (herramienta) {
            case "consultar_mis_mascotas":
                List<InfoSanitariaBE> mascotas = asistenteRepository.getInfoSanitaria(usuario);
                if (mascotas.isEmpty()) {
                    return "El usuario no tiene mascotas registradas.";
                }
                return gson.toJson(mascotas);
            case "consultar_veterinarias":
                return gson.toJson(veterinariasRepository.getVeterinarias());
            default:
                return "La herramienta " + herramienta + " no existe.";
        }
    }

    protected abstract List<String> elegirHerramientas(String consulta);
    protected abstract String generarRespuestaFinal(String inputFinal);

}
