package ar.edu.ubp.das.mascotasrest.asistente.resources;

import ar.edu.ubp.das.mascotasrest.BE.UsuarioBE;
import ar.edu.ubp.das.mascotasrest.asistente.BE.ConsultaBE;
import ar.edu.ubp.das.mascotasrest.asistente.services.AsistenteService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/asistente")
public class AsistenteResource {

    private static final Logger logger = LoggerFactory.getLogger(AsistenteResource.class);

    @Autowired
    @Qualifier("OpenRouterService")
    private AsistenteService asistenteService;

    @PostMapping("/consulta")
    public ResponseEntity consultar(@RequestAttribute UsuarioBE usuario, @RequestBody ConsultaBE consulta) {
        if (consulta.getConsulta() == null || consulta.getConsulta().isBlank()) {
            return ResponseEntity.status(HttpStatus.BAD_REQUEST).body("Debe escribir una consulta.");
        }

        try {
            return ResponseEntity.ok(asistenteService.responder(consulta, usuario));
        }
        catch (Exception e) {
            logger.error("Error al consultar al asistente", e);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE).body("El asistente no está disponible en este momento.");
        }
    }

}
