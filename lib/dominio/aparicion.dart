import 'dart:math' as math;

import 'geo.dart';
import 'personaje.dart';

/// Personaje escondido en una coordenada del recorrido.
class Aparicion {
  final Personaje personaje;
  final Coordenada coordenada;

  const Aparicion(this.personaje, this.coordenada);
}

/// Punto al azar entre dos radios, distribuido uniformemente por área.
Coordenada puntoAleatorio(
  Coordenada centro,
  double min,
  double max,
  math.Random random,
) {
  final distancia = math.sqrt(
    min * min + random.nextDouble() * (max * max - min * min),
  );
  return destino(centro, random.nextDouble() * 360, distancia);
}

/// Genera una aparición por personaje con un generador aleatorio inyectado.
List<Aparicion> generarApariciones({
  required Coordenada centro,
  required List<Personaje> personajes,
  required math.Random random,
  double radioMin = 60,
  double radioMax = 500,
}) => [
  for (final personaje in personajes)
    Aparicion(personaje, puntoAleatorio(centro, radioMin, radioMax, random)),
];
