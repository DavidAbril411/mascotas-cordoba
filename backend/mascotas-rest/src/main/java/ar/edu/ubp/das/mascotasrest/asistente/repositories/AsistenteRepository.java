package ar.edu.ubp.das.mascotasrest.asistente.repositories;

import ar.edu.ubp.das.mascotasrest.BE.PublicacionBE;
import ar.edu.ubp.das.mascotasrest.BE.UsuarioBE;
import ar.edu.ubp.das.mascotasrest.asistente.BE.InfoSanitariaBE;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class AsistenteRepository {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    public List<InfoSanitariaBE> getInfoSanitaria(UsuarioBE usuario) {
        return jdbcTemplate.query(
            "exec dbo.get_info_sanitaria_ciudadano ?",
            new BeanPropertyRowMapper<>(InfoSanitariaBE.class),
            usuario.getCuil()
        );
    }

    public List<PublicacionBE> getMascotasRefugio(UsuarioBE usuario) {
        return jdbcTemplate.query("exec dbo.get_mascotas_refugio ?",
                new BeanPropertyRowMapper<>(PublicacionBE.class), usuario.getIdRefugio());
    }
}
