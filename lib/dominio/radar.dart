import 'dart:math' as math;

import 'geo.dart';

/// Coordenadas relativas al radar: arriba siempre representa el rumbo del jugador.
(double, double)? puntoEnRadar({
  required Coordenada usuario,
  required double rumbo,
  required Coordenada objetivo,
  double alcance = 500,
}) {
  final distancia = distanciaMetros(usuario, objetivo);
  if (distancia > alcance) return null;
  final diferencia =
      diferenciaAngular(rumboGrados(usuario, objetivo), rumbo) * math.pi / 180;
  final fraccion = distancia / alcance;
  return (fraccion * math.sin(diferencia), -fraccion * math.cos(diferencia));
}

/// El orden sigue la distancia: índice menor = más cerca/más caliente.
enum Temperatura { ardiente, caliente, tibio, frio, helado }

Temperatura temperaturaPorDistancia(double metros) {
  if (metros <= 15) return Temperatura.ardiente;
  if (metros <= 50) return Temperatura.caliente;
  if (metros <= 150) return Temperatura.tibio;
  if (metros <= 400) return Temperatura.frio;
  return Temperatura.helado;
}

extension TextoTemperatura on Temperatura {
  String get texto => switch (this) {
    Temperatura.helado => '  Helado',
    Temperatura.frio => '  Frío',
    Temperatura.tibio => '  Tibio',
    Temperatura.caliente => '  Caliente',
    Temperatura.ardiente => '  ¡Ardiendo! Atrápalo',
  };
}
