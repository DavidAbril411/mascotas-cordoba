package ar.edu.ubp.das.mascotasrest.mascotas.repositories;

import ar.edu.ubp.das.mascotasrest.BE.UsuarioBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.CarnetBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.MascotaBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.PracticaBE;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class MascotasRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Value("${security.carnet-secret}")
    private String carnetSecret;

    public List<MascotaBE> getMascotas(UsuarioBE usuario) {
        return jdbcTemplate.query(
            "exec dbo.get_mascotas_ciudadano ?",
            new BeanPropertyRowMapper<>(MascotaBE.class),
            usuario.getCuil()
        );
    }

    public List<CarnetBE> getCarnet(UsuarioBE usuario, MascotaBE mascota) {
        return jdbcTemplate.query(
            "exec dbo.get_carnet_mascota ?, ?, ?",
            new BeanPropertyRowMapper<>(CarnetBE.class),
            usuario.getCuil(),
            mascota.getNroRegMunicipal(),
            carnetSecret
        );
    }

    public List<PracticaBE> getPracticasVigentes(MascotaBE mascota) {
        return jdbcTemplate.query(
            "exec dbo.get_practicas_vigentes ?",
            new BeanPropertyRowMapper<>(PracticaBE.class),
            mascota.getNroRegMunicipal()
        );
    }

}
