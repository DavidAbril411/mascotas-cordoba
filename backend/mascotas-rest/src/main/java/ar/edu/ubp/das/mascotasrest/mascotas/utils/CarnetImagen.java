package ar.edu.ubp.das.mascotasrest.mascotas.utils;

import ar.edu.ubp.das.mascotasrest.mascotas.BE.CarnetBE;
import ar.edu.ubp.das.mascotasrest.mascotas.BE.PracticaBE;

import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.geom.RoundRectangle2D;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.Base64;

// Dibuja el carnet sanitario como imagen PNG (solo Java estándar: java.awt + ImageIO)
public class CarnetImagen {

    private static final Color VERDE = new Color(25, 135, 84);
    private static final Color VERDE_CLARO = new Color(232, 245, 238);
    private static final Color GRIS = new Color(108, 117, 125);
    private static final Color TEXTO = new Color(33, 37, 41);
    private static final Color ROJO = new Color(220, 53, 69);

    private static final int ANCHO = 1200;
    private static final int ALTO_FILA = 36;

    public static String generar(CarnetBE carnet) {
        int filas = Math.max(carnet.getPracticas().size(), 1);
        int alto = 500 + filas * ALTO_FILA;

        BufferedImage imagen = new BufferedImage(ANCHO, alto, BufferedImage.TYPE_INT_ARGB);
        Graphics2D g = imagen.createGraphics();
        g.setRenderingHint(RenderingHints.KEY_ANTIALIASING, RenderingHints.VALUE_ANTIALIAS_ON);
        g.setRenderingHint(RenderingHints.KEY_TEXT_ANTIALIASING, RenderingHints.VALUE_TEXT_ANTIALIAS_ON);

        // Tarjeta con bordes redondeados
        g.setClip(new RoundRectangle2D.Float(0, 0, ANCHO, alto, 40, 40));
        g.setColor(Color.WHITE);
        g.fillRect(0, 0, ANCHO, alto);

        // Encabezado
        g.setColor(VERDE);
        g.fillRect(0, 0, ANCHO, 120);
        g.setColor(Color.WHITE);
        g.setFont(new Font("SansSerif", Font.PLAIN, 18));
        g.drawString("MUNICIPALIDAD DE CÓRDOBA · PROGRAMA DE BIENESTAR ANIMAL", 40, 45);
        g.setFont(new Font("SansSerif", Font.BOLD, 36));
        g.drawString("Carnet sanitario digital", 40, 90);
        g.setFont(new Font("SansSerif", Font.PLAIN, 18));
        derecha(g, "NRM", ANCHO - 40, 45);
        g.setFont(new Font("SansSerif", Font.BOLD, 34));
        derecha(g, carnet.getNrm(), ANCHO - 40, 90);

        // Datos de la mascota y del propietario
        g.setColor(TEXTO);
        g.setFont(new Font("SansSerif", Font.BOLD, 32));
        g.drawString(carnet.getNombre(), 40, 175);

        g.setFont(new Font("SansSerif", Font.PLAIN, 20));
        g.setColor(GRIS);
        String datos = valor(carnet.getNomEspecie())
                + " · " + ("H".equals(carnet.getSexo()) ? "Hembra" : "Macho")
                + (carnet.getRaza() != null ? " · " + carnet.getRaza() : "")
                + (carnet.getAnioNacimiento() != null ? " · Nacimiento: " + carnet.getAnioNacimiento() : "")
                + (carnet.getMicrochip() != null ? " · Microchip: " + carnet.getMicrochip() : "");
        g.drawString(datos, 40, 212);
        g.drawString("Propietario: " + carnet.getPropietario() + " · CUIL " + cuil(carnet.getCuilPropietario()), 40, 245);

        // Prácticas vigentes
        int y = 300;
        g.setColor(TEXTO);
        g.setFont(new Font("SansSerif", Font.BOLD, 22));
        g.drawString("Información sanitaria vigente", 40, y);

        y += 20;
        g.setColor(VERDE_CLARO);
        g.fillRect(40, y, ANCHO - 80, ALTO_FILA);
        g.setColor(VERDE);
        g.setFont(new Font("SansSerif", Font.BOLD, 16));
        int[] columnas = {55, 230, 360, 790, 920};
        String[] titulos = {"Práctica", "Fecha", "Detalle", "Vence", "Veterinaria"};
        for (int i = 0; i < columnas.length; i++) {
            g.drawString(titulos[i], columnas[i], y + 24);
        }

        g.setFont(new Font("SansSerif", Font.PLAIN, 16));
        y += ALTO_FILA;
        if (carnet.getPracticas().isEmpty()) {
            g.setColor(GRIS);
            g.drawString("La mascota todavía no tiene atenciones registradas.", columnas[0], y + 24);
            y += ALTO_FILA;
        }
        for (PracticaBE practica : carnet.getPracticas()) {
            g.setColor(TEXTO);
            g.drawString(practica.getTipoAtencion(), columnas[0], y + 24);
            g.drawString(practica.getFechaAtencion(), columnas[1], y + 24);
            g.drawString(cortar(g, valor(practica.getDetalleAtencion()), 410), columnas[2], y + 24);
            if (practica.isVencida()) {
                g.setColor(ROJO);
            }
            g.drawString(practica.getFechaVencimiento() != null ? practica.getFechaVencimiento() : "-", columnas[3], y + 24);
            g.setColor(TEXTO);
            g.drawString(cortar(g, practica.getVeterinaria(), ANCHO - 40 - columnas[4]), columnas[4], y + 24);
            g.setColor(new Color(222, 226, 230));
            g.drawLine(40, y + ALTO_FILA, ANCHO - 40, y + ALTO_FILA);
            y += ALTO_FILA;
        }

        // Código de verificación
        g.setColor(VERDE_CLARO);
        g.fillRect(0, alto - 110, ANCHO, 110);
        g.setColor(GRIS);
        g.setFont(new Font("SansSerif", Font.PLAIN, 16));
        g.drawString("Código de verificación", 40, alto - 70);
        g.drawString("Emitido el " + carnet.getFechaEmision(), 40, alto - 30);
        derecha(g, "Vigente mientras no se registren nuevas atenciones", ANCHO - 40, alto - 30);
        g.setColor(VERDE);
        g.setFont(new Font("Monospaced", Font.BOLD, 30));
        g.drawString(carnet.getCodVerificacion(), 260, alto - 66);

        g.dispose();

        try {
            ByteArrayOutputStream salida = new ByteArrayOutputStream();
            ImageIO.write(imagen, "png", salida);
            return "data:image/png;base64," + Base64.getEncoder().encodeToString(salida.toByteArray());
        }
        catch (IOException e) {
            throw new IllegalStateException("No se pudo generar la imagen del carnet.", e);
        }
    }

    private static void derecha(Graphics2D g, String texto, int x, int y) {
        g.drawString(texto, x - g.getFontMetrics().stringWidth(texto), y);
    }

    private static String cortar(Graphics2D g, String texto, int ancho) {
        if (g.getFontMetrics().stringWidth(texto) <= ancho) {
            return texto;
        }
        while (texto.length() > 1 && g.getFontMetrics().stringWidth(texto + "…") > ancho) {
            texto = texto.substring(0, texto.length() - 1);
        }
        return texto + "…";
    }

    private static String valor(String texto) {
        return texto != null ? texto : "-";
    }

    private static String cuil(String cuil) {
        return cuil.substring(0, 2) + "-" + cuil.substring(2, 10) + "-" + cuil.substring(10);
    }

}
