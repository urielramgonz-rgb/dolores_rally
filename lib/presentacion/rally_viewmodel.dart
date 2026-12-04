import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../dominio/almacen.dart';
import '../dominio/aparicion.dart';
import '../dominio/excepciones.dart';
import '../dominio/fuentes.dart';
import '../dominio/geo.dart';
import '../dominio/motor_ar.dart';
import '../dominio/partida.dart';
import '../dominio/personaje.dart';
import '../dominio/radar.dart';

/// Coordina sensores, reglas de juego y datos que consume la presentación.
class RallyViewModel extends ChangeNotifier {
  static const double limiteLejos = 3000;

  final FuentePosicion posicion;
  final FuenteBrujula brujula;
  final AlmacenColeccion almacen;
  final Coordenada centro;
  final double campoVision;
  final double radioMax;
  late final Partida partida;

  RallyViewModel({
    required this.posicion,
    required this.brujula,
    required this.almacen,
    required List<Personaje> personajes,
    required this.centro,
    required math.Random random,
    this.campoVision = 60,
    this.radioMax = 600,
  }) {
    partida = Partida(
      generarApariciones(
        centro: centro,
        personajes: personajes,
        random: random,
        radioMax: 500,
      ),
      reubicar: () => puntoAleatorio(centro, 60, 500, random),
    );
  }

  Coordenada? usuario;
  double? rumbo;
  List<Visible> visibles = [];
  String? error;

  StreamSubscription<Coordenada>? _subPosicion;
  StreamSubscription<double>? _subBrujula;

  bool get esperando => usuario == null || rumbo == null;

  bool get lejosDeDolores =>
      usuario != null && distanciaMetros(usuario!, centro) > limiteLejos;

  Aparicion? get masCercano {
    final jugador = usuario;
    if (jugador == null || partida.pendientes.isEmpty) return null;
    final pendientes = [...partida.pendientes];
    pendientes.sort(
      (a, b) => distanciaMetros(
        jugador,
        a.coordenada,
      ).compareTo(distanciaMetros(jugador, b.coordenada)),
    );
    return pendientes.first;
  }

  double? get distanciaAlMasCercano {
    final cercano = masCercano;
    final jugador = usuario;
    if (cercano == null || jugador == null) return null;
    return distanciaMetros(jugador, cercano.coordenada);
  }

  Temperatura? get temperatura {
    final distancia = distanciaAlMasCercano;
    return distancia == null ? null : temperaturaPorDistancia(distancia);
  }

  List<(double, double)> get puntosRadar {
    final jugador = usuario;
    final orientacion = rumbo;
    if (jugador == null || orientacion == null) return const [];
    final puntos = <(double, double)>[];
    for (final aparicion in partida.pendientes) {
      final punto = puntoEnRadar(
        usuario: jugador,
        rumbo: orientacion,
        objetivo: aparicion.coordenada,
        alcance: radioMax,
      );
      if (punto != null) puntos.add(punto);
    }
    return puntos;
  }

  Future<void> iniciar() async {
    partida.restaurar(await almacen.cargarCapturados());
    _subPosicion = posicion.posiciones.listen((coordenada) {
      usuario = coordenada;
      _recalcular();
    }, onError: _alFallar);
    _subBrujula = brujula.rumbos.listen((grados) {
      rumbo = rumbo == null ? grados : suavizarAngulo(rumbo!, grados);
      _recalcular();
    }, onError: _alFallar);
    notifyListeners();
  }

  void _alFallar(Object error) {
    this.error = mensajeSeguro(error);
    notifyListeners();
  }

  void _recalcular() {
    final jugador = usuario;
    final orientacion = rumbo;
    if (jugador != null && orientacion != null) {
      visibles = calcularVisibles(
        usuario: jugador,
        rumbo: orientacion,
        apariciones: partida.pendientes,
        campoVision: campoVision,
        radioMax: radioMax,
      );
    }
    notifyListeners();
  }

  Future<ResultadoCaptura> capturar(String id, int opcion) async {
    final jugador = usuario;
    Aparicion? aparicion;
    for (final item in partida.todas) {
      if (item.personaje.id == id) {
        aparicion = item;
        break;
      }
    }
    final distancia = jugador == null || aparicion == null
        ? double.infinity
        : distanciaMetros(jugador, aparicion.coordenada);
    final resultado = partida.capturar(id, opcion, distancia);

    if (resultado is Capturado) {
      await almacen.guardarCapturados(partida.capturados);
      if (partida.puntos > await almacen.cargarMejorPuntaje()) {
        await almacen.guardarMejorPuntaje(partida.puntos);
      }
    }

    _recalcular();
    return resultado;
  }

  @override
  void dispose() {
    unawaited(_subPosicion?.cancel());
    unawaited(_subBrujula?.cancel());
    super.dispose();
  }
}
