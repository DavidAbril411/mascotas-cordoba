package ar.edu.ubp.das.mascotasrest.mascotas.resources;

import ar.edu.ubp.das.mascotasrest.BE.UsuarioBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.CarnetBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.MascotaBE;
import ar.edu.ubp.das.mascotasrest.mascotas.repositories.MascotasRepository;
import ar.edu.ubp.das.mascotasrest.mascotas.utils.CarnetImagen;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/mascotas")
public class MascotasResource {

    @Autowired
    private MascotasRepository repository;

    @GetMapping("/listado")
    public ResponseEntity<List<MascotaBE>> getMascotas(@RequestAttribute UsuarioBE usuario) {
        return ResponseEntity.ok(repository.getMascotas(usuario));
    }

    @GetMapping("/{nroRegMunicipal}/carnet")
    public ResponseEntity getCarnet(@RequestAttribute UsuarioBE usuario, @PathVariable int nroRegMunicipal) {
        MascotaBE mascota = new MascotaBE();
        mascota.setNroRegMunicipal(nroRegMunicipal);

        List<CarnetBE> carnets = repository.getCarnet(usuario, mascota);
        if (carnets.isEmpty()) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body("La mascota no está asociada a su perfil.");
        }

        CarnetBE carnet = carnets.get(0);
        carnet.setPracticas(repository.getPracticasVigentes(mascota));
        carnet.setImagen(CarnetImagen.generar(carnet));

        return ResponseEntity.ok(carnet);
    }

}
