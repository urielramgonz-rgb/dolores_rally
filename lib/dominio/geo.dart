import 'dart:math' as math;

/// Matemáticas para la realidad aumentada basada en ubicación.
/// Este archivo no depende de Flutter, GPS ni cámara.
class Coordenada {
  final double lat;
  final double lon;

  const Coordenada(this.lat, this.lon);

  @override
  String toString() => '(${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)})';
}

const double _radioTierra = 6371000;

double _rad(double grados) => grados * math.pi / 180;
double _grados(double radianes) => radianes * 180 / math.pi;

/// Distancia en metros entre dos coordenadas usando la fórmula de Haversine.
double distanciaMetros(Coordenada a, Coordenada b) {
  final dLat = _rad(b.lat - a.lat);
  final dLon = _rad(b.lon - a.lon);
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(a.lat)) *
          math.cos(_rad(b.lat)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * _radioTierra * math.asin(math.sqrt(h.clamp(0.0, 1.0).toDouble()));
}

/// Rumbo en grados desde [a] hasta [b]: 0° norte, 90° este.
double rumboGrados(Coordenada a, Coordenada b) {
  final dLon = _rad(b.lon - a.lon);
  final lat1 = _rad(a.lat);
  final lat2 = _rad(b.lat);
  final y = math.sin(dLon) * math.cos(lat2);
  final x =
      math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
  return normalizar360(_grados(math.atan2(y, x)));
}

/// Normaliza un ángulo al intervalo [0, 360), absorbiendo el error de redondeo
/// que puede representar el norte como un valor prácticamente igual a 360°.
double normalizar360(double grados) {
  final normalizado = ((grados % 360) + 360) % 360;
  return normalizado >= 360 - 1e-9 ? 0 : normalizado;
}

/// Giro corto, de -180° a 180°, para ir de [actual] a [objetivo].
double diferenciaAngular(double objetivo, double actual) {
  var diferencia = normalizar360(objetivo - actual);
  if (diferencia > 180) diferencia -= 360;
  return diferencia;
}

/// Suavizado circular para sensores de brújula.
double suavizarAngulo(double anterior, double nuevo, {double alfa = 0.2}) =>
    normalizar360(anterior + alfa * diferenciaAngular(nuevo, anterior));

/// Proyección horizontal en pantalla o null si queda fuera del campo de visión.
double? posicionHorizontal(double diferencia, {double campoVision = 60}) {
  if (diferencia.abs() > campoVision / 2) return null;
  return 0.5 + diferencia / campoVision;
}

String formatearDistancia(double metros) => metros < 1000
    ? '${metros.round()} m'
    : '${(metros / 1000).toStringAsFixed(1)} km';

String nombreCardinal(double grados) {
  const puntos = ['N', 'NE', 'E', 'SE', 'S', 'SO', 'O', 'NO'];
  return puntos[((normalizar360(grados) + 22.5) ~/ 45) % 8];
}

/// Coordenada a la que se llega caminando [metros] con el [rumbo] indicado.
Coordenada destino(Coordenada origen, double rumbo, double metros) {
  final d = metros / _radioTierra;
  final br = _rad(rumbo);
  final lat1 = _rad(origen.lat);
  final lon1 = _rad(origen.lon);
  final lat2 = math.asin(
    math.sin(lat1) * math.cos(d) + math.cos(lat1) * math.sin(d) * math.cos(br),
  );
  final lon2 =
      lon1 +
      math.atan2(
        math.sin(br) * math.sin(d) * math.cos(lat1),
        math.cos(d) - math.sin(lat1) * math.sin(lat2),
      );
  return Coordenada(_grados(lat2), ((_grados(lon2) + 540) % 360) - 180);
}
