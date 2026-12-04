import 'geo.dart';

/// Contrato para una fuente de coordenadas, real o simulada.
abstract class FuentePosicion {
  Stream<Coordenada> get posiciones;
}

/// Contrato para una fuente de rumbos en grados (0° = norte).
abstract class FuenteBrujula {
  Stream<double> get rumbos;
}
