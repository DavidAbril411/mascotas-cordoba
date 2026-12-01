package ar.edu.ubp.das.mascotasrest.mascotas.BE;

public class MascotaBE {

    private int nroRegMunicipal;
    private String nrm;
    private String nombre;
    private String nomEspecie;
    private String raza;
    private String sexo;
    private String edad;
    private String microchip;
    private boolean vive;
    private String estadoSanitario;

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

    public String getEdad() {
        return edad;
    }

    public void setEdad(String edad) {
        this.edad = edad;
    }

    public String getMicrochip() {
        return microchip;
    }

    public void setMicrochip(String microchip) {
        this.microchip = microchip;
    }

    public boolean isVive() {
        return vive;
    }

    public void setVive(boolean vive) {
        this.vive = vive;
    }

    public String getEstadoSanitario() {
        return estadoSanitario;
    }

    public void setEstadoSanitario(String estadoSanitario) {
        this.estadoSanitario = estadoSanitario;
    }

}
