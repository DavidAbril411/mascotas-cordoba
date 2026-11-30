package ar.edu.ubp.das.mascotasrest.mascotas.BE;

import java.util.List;

public class CarnetBE {

    private int nroRegMunicipal;
    private String nrm;
    private String nombre;
    private String nomEspecie;
    private String raza;
    private String sexo;
    private Integer anioNacimiento;
    private String microchip;
    private String propietario;
    private String cuilPropietario;
    private String fechaEmision;
    private String codVerificacion;
    private List<PracticaBE> practicas;
    private String imagen;

    public int getNroRegMunicipal() {
        return nroRegMunicipal;
    }

    public void setNroRegMunicipal(int nroRegMunicipal) {
        this.nroRegMunicipal = nroRegMunicipal;
    }

    public String getNrm() {
        return nrm;
    }

    public void setNrm(String nrm) {
        this.nrm = nrm;
    }

    public String getNombre() {
        return nombre;
    }

    public void setNombre(String nombre) {
        this.nombre = nombre;
    }

    public String getNomEspecie() {
        return nomEspecie;
    }

    public void setNomEspecie(String nomEspecie) {
        this.nomEspecie = nomEspecie;
    }

    public String getRaza() {
        return raza;
    }

    public void setRaza(String raza) {
        this.raza = raza;
    }

    public String getSexo() {
        return sexo;
    }

    public void setSexo(String sexo) {
        this.sexo = sexo;
    }

    public Integer getAnioNacimiento() {
        return anioNacimiento;
    }

    public void setAnioNacimiento(Integer anioNacimiento) {
        this.anioNacimiento = anioNacimiento;
    }

    public String getMicrochip() {
        return microchip;
    }

    public void setMicrochip(String microchip) {
        this.microchip = microchip;
    }

    public String getPropietario() {
        return propietario;
    }

    public void setPropietario(String propietario) {
        this.propietario = propietario;
    }

    public String getCuilPropietario() {
        return cuilPropietario;
    }

    public void setCuilPropietario(String cuilPropietario) {
        this.cuilPropietario = cuilPropietario;
    }

    public String getFechaEmision() {
        return fechaEmision;
    }

    public void setFechaEmision(String fechaEmision) {
        this.fechaEmision = fechaEmision;
    }

    public String getCodVerificacion() {
        return codVerificacion;
    }

    public void setCodVerificacion(String codVerificacion) {
        this.codVerificacion = codVerificacion;
    }

    public List<PracticaBE> getPracticas() {
        return practicas;
    }

    public void setPracticas(List<PracticaBE> practicas) {
        this.practicas = practicas;
    }

    public String getImagen() {
        return imagen;
    }

    public void setImagen(String imagen) {
        this.imagen = imagen;
    }

}
