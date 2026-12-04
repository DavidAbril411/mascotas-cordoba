package ar.edu.ubp.das.mascotasrest.asistente.services;

import ar.edu.ubp.das.mascotasrest.asistente.BE.MensajeBE;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;

import java.util.ArrayList;
import java.util.List;

@Service("OpenRouterService")
public class OpenRouterService extends AsistenteService {

    private final RestClient openRouterClient;

    private static final String OPENROUTER_INSTRUCTIONS_REACT = """
        Eres el asistente virtual de Mascotas Córdoba y utilizas razonamiento ReAct para decidir qué información necesitas.

        ### PASO 1: THOUGHT (Evaluación de la consulta)
        - Si la consulta NO trata sobre animales o mascotas (por ejemplo: deportes, política, recetas de cocina, programación), determina que está FUERA DE TEMA.
        - Si la consulta pregunta por las mascotas del usuario (sus vacunas, desparasitaciones, castraciones, vencimientos, qué le falta o cuándo le toca), determina que necesitas los datos de SUS mascotas.
        - Si la consulta pregunta dónde vacunar, castrar o atender a una mascota, o por las veterinarias adheridas, determina que necesitas el listado de veterinarias.
        - Si pregunta por las mascotas de su refugio (en adopción, publicaciones, cuántas tiene), necesitas las mascotas de SU refugio.
        - Ten en cuenta los mensajes anteriores para entender a qué se refiere la consulta
        
        ### PASO 2: ACTION (Llamada a Tool o Respuesta)
        - Si necesitas los datos de sus mascotas: ejecuta la herramienta 'consultar_mis_mascotas'.
        - Si necesitas las veterinarias: ejecuta la herramienta 'consultar_veterinarias'.
        - Si necesitas las mascotas de su refugio: ejecuta la herramienta 'consultar_mascotas_refugio'.
        - Si necesitas dos cosas, ejecuta las dos herramientas que necesites.
        - Si necesitas las tres cosas, ejecuta las tres herramientas.
        - Si la consulta pregunta por las mascotas de OTRA persona (un vecino, un familiar, alguien por su nombre): NO ejecutes 'consultar_mis_mascotas', porque solo trae las del usuario.
        - Si está FUERA DE TEMA o es una pregunta general sobre animales: NO ejecutes ninguna función (Tool).
        """;

    public OpenRouterService(@Value("${openrouter.base-url}") String baseUrl,
                             @Value("${openrouter.api-key}") String apiKey,
                             @Value("${openrouter.model}") String model) {
        super(model);
        this.openRouterClient = RestClient.builder()
                .baseUrl(baseUrl)
                .defaultHeader("Authorization", "Bearer " + apiKey)
                .build();
    }

    @Override
    protected List<String> elegirHerramientas(String consulta, List<MensajeBE> historial) {
        JsonArray tools = new JsonArray();
        tools.add(crearHerramienta("consultar_mis_mascotas",
                "Obtiene las mascotas registradas a nombre del usuario que inició sesión, con su información sanitaria: vacunas, desparasitaciones, castraciones y esterilizaciones, con la fecha de atención, la fecha de vencimiento y la veterinaria que la registró."));
        tools.add(crearHerramienta("consultar_veterinarias",
                "Obtiene las veterinarias adheridas al programa que están activas, con su domicilio, teléfono, horarios y los servicios que prestan."));
        tools.add(crearHerramienta("consultar_mascotas_refugio",
                "Obtiene las mascotas del refugio del usuario que inició sesión (solo si es responsable"
                        + " de un refugio), con el estado de su publicación: activa, pausada o finalizada."));

        JsonObject requestBody = new JsonObject();
        requestBody.addProperty("model", model);

        JsonArray messages = new JsonArray();
        JsonObject systemMsg = new JsonObject();
        systemMsg.addProperty("role", "system");
        systemMsg.addProperty("content", OPENROUTER_INSTRUCTIONS_REACT);
        messages.add(systemMsg);
        agregarHistorial(messages, historial);

        JsonObject userMsg = new JsonObject();
        userMsg.addProperty("role", "user");
        userMsg.addProperty("content", "Aplica el razonamiento ReAct para la siguiente consulta: " + consulta);
        messages.add(userMsg);

        requestBody.add("messages", messages);
        requestBody.add("tools", tools);

        JsonObject messageObj = enviar(requestBody);

        List<String> herramientas = new ArrayList<>();
        if (messageObj.has("tool_calls") && messageObj.get("tool_calls").isJsonArray()) {
            for (var element : messageObj.getAsJsonArray("tool_calls")) {
                JsonObject func = element.getAsJsonObject().getAsJsonObject("function");
                String nombre = func.get("name").getAsString();
                if (!herramientas.contains(nombre)) {
                    herramientas.add(nombre);
                }
            }
        }
        return herramientas;
    }

    @Override
    protected String generarRespuestaFinal(String inputFinal, List<MensajeBE> historial) {
        JsonObject requestBody = new JsonObject();
        requestBody.addProperty("model", model);

        JsonArray messages = new JsonArray();
        JsonObject systemMsg = new JsonObject();
        systemMsg.addProperty("role", "system");
        systemMsg.addProperty("content", INSTRUCTIONS_FINAL);
        messages.add(systemMsg);
        agregarHistorial(messages, historial);

        JsonObject userMsg = new JsonObject();
        userMsg.addProperty("role", "user");
        userMsg.addProperty("content", inputFinal);
        messages.add(userMsg);

        requestBody.add("messages", messages);

        return enviar(requestBody).get("content").getAsString();
    }

    private JsonObject crearHerramienta(String nombre, String descripcion) {
        JsonObject toolSchema = new JsonObject();
        toolSchema.addProperty("type", "function");

        JsonObject functionObj = new JsonObject();
        functionObj.addProperty("name", nombre);
        functionObj.addProperty("description", descripcion);

        // Sin parámetros: los datos siempre son del usuario que inició sesión (sale del token, no del modelo)
        JsonObject parameters = new JsonObject();
        parameters.addProperty("type", "object");
        parameters.add("properties", new JsonObject());
        functionObj.add("parameters", parameters);

        toolSchema.add("function", functionObj);
        return toolSchema;
    }

    private JsonObject enviar(JsonObject requestBody) {
        String rawResponse = openRouterClient.post()
                .uri("/chat/completions")
                .contentType(MediaType.APPLICATION_JSON)
                .body(gson.toJson(requestBody))
                .retrieve()
                .body(String.class);

        if (rawResponse == null || rawResponse.isBlank()) {
            throw new IllegalStateException("Respuesta vacía del proveedor de IA.");
        }

        JsonObject responseJson = JsonParser.parseString(rawResponse).getAsJsonObject();
        return responseJson.getAsJsonArray("choices")
                .get(0).getAsJsonObject()
                .getAsJsonObject("message");
    }

    private void agregarHistorial(JsonArray messages, List<MensajeBE> historial) {
        for (MensajeBE mensaje : historial) {
            JsonObject msg = new JsonObject();
            msg.addProperty("role", mensaje.getRol());
            msg.addProperty("content", mensaje.getContenido());
            messages.add(msg);
        }
    }
}
