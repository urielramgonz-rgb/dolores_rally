import 'aparicion.dart';
import 'geo.dart';

/// Aparición visible y sus coordenadas para dibujarla en la pantalla.
class Visible {
  final Aparicion aparicion;
  final double distancia;
  final double x;
  final double profundidad;
  final double escala;

  const Visible(
    this.aparicion,
    this.distancia,
    this.x,
    this.profundidad,
    this.escala,
  );
}

/// Calcula qué apariciones entran en el campo de visión horizontal.
List<Visible> calcularVisibles({
  required Coordenada usuario,
  required double rumbo,
  required Iterable<Aparicion> apariciones,
  double campoVision = 60,
  double radioMax = 600,
}) {
  final visibles = <Visible>[];
  for (final aparicion in apariciones) {
    final distancia = distanciaMetros(usuario, aparicion.coordenada);
    if (distancia > radioMax) continue;

    final diferencia = diferenciaAngular(
      rumboGrados(usuario, aparicion.coordenada),
      rumbo,
    );
    final x = posicionHorizontal(diferencia, campoVision: campoVision);
    if (x == null) continue;

    final profundidad = (distancia / radioMax).clamp(0.0, 1.0).toDouble();
    visibles.add(
      Visible(aparicion, distancia, x, profundidad, 1.2 - 0.6 * profundidad),
    );
  }

  // Dibujar los lejanos primero permite que los cercanos queden por encima.
  visibles.sort((a, b) => b.distancia.compareTo(a.distancia));
  return visibles;
}
