import 'dart:async';
import 'dart:math';

import 'package:dolores_rally/dominio/almacen.dart';
import 'package:dolores_rally/dominio/catalogo.dart';
import 'package:dolores_rally/dominio/excepciones.dart';
import 'package:dolores_rally/dominio/fuentes.dart';
import 'package:dolores_rally/dominio/geo.dart';
import 'package:dolores_rally/dominio/partida.dart';
import 'package:dolores_rally/dominio/radar.dart';
import 'package:dolores_rally/presentacion/rally_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

class PosicionFalsa implements FuentePosicion {
  final c = StreamController<Coordenada>.broadcast();

  @override
  Stream<Coordenada> get posiciones => c.stream;
}

class BrujulaFalsa implements FuenteBrujula {
  final c = StreamController<double>.broadcast();

  @override
  Stream<double> get rumbos => c.stream;
}

void main() {
  late PosicionFalsa gps;
  late BrujulaFalsa brujula;
  late AlmacenMemoria almacen;

  Future<RallyViewModel> crear() async {
    gps = PosicionFalsa();
    brujula = BrujulaFalsa();
    almacen = AlmacenMemoria();
    final viewModel = RallyViewModel(
      posicion: gps,
      brujula: brujula,
      almacen: almacen,
      personajes: personajes,
      centro: origen,
      random: Random(42),
    );
    await viewModel.iniciar();
    return viewModel;
  }

  Future<void> cerrar(RallyViewModel viewModel) async {
    viewModel.dispose();
    await gps.c.close();
    await brujula.c.close();
  }

  test('mientras falte GPS o brújula, está esperando', () async {
    final viewModel = await crear();
    expect(viewModel.esperando, true);
    gps.c.add(origen);
    await pumpEventQueue();
    expect(viewModel.esperando, true);
    await cerrar(viewModel);
  });

  test('con GPS y brújula calcula visibles, radar y temperatura', () async {
    final viewModel = await crear();
    gps.c.add(origen);
    brujula.c.add(0);
    await pumpEventQueue();
    expect(viewModel.esperando, false);
    expect(viewModel.temperatura, isNotNull);
    expect(viewModel.puntosRadar, isNotEmpty);
    await cerrar(viewModel);
  });

  test('el más cercano es el que marca la temperatura', () async {
    final viewModel = await crear();
    final objetivo = viewModel.partida.todas.first;
    gps.c.add(destino(objetivo.coordenada, 90, 8));
    brujula.c.add(0);
    await pumpEventQueue();
    expect(viewModel.masCercano!.personaje.id, objetivo.personaje.id);
    expect(viewModel.temperatura, Temperatura.ardiente);
    await cerrar(viewModel);
  });

  test(
    'capturar con respuesta correcta suma puntos y guarda el progreso',
    () async {
      final viewModel = await crear();
      final objetivo = viewModel.partida.todas.first;
      gps.c.add(destino(objetivo.coordenada, 0, 5));
      brujula.c.add(0);
      await pumpEventQueue();

      final correcta = objetivo.personaje.pregunta.correcta;
      final resultado = await viewModel.capturar(
        objetivo.personaje.id,
        correcta,
      );
      expect(resultado, isA<Capturado>());
      expect(viewModel.partida.puntos, 100);
      expect(await almacen.cargarCapturados(), {objetivo.personaje.id});
      expect(await almacen.cargarMejorPuntaje(), 100);
      await cerrar(viewModel);
    },
  );

  test(
    'capturar estando lejos lanza LejosException y no guarda nada',
    () async {
      final viewModel = await crear();
      gps.c.add(origen);
      brujula.c.add(0);
      await pumpEventQueue();
      final objetivo = viewModel.partida.todas.first;
      expect(
        () => viewModel.capturar(objetivo.personaje.id, 0),
        throwsA(isA<LejosException>()),
      );
      expect(await almacen.cargarCapturados(), isEmpty);
      await cerrar(viewModel);
    },
  );

  test('al iniciar restaura el progreso guardado', () async {
    gps = PosicionFalsa();
    brujula = BrujulaFalsa();
    almacen = AlmacenMemoria();
    await almacen.guardarCapturados({'hidalgo'});
    final viewModel = RallyViewModel(
      posicion: gps,
      brujula: brujula,
      almacen: almacen,
      personajes: personajes,
      centro: origen,
      random: Random(1),
    );
    await viewModel.iniciar();
    expect(viewModel.partida.estaCapturado('hidalgo'), true);
    expect(viewModel.partida.pendientes.length, personajes.length - 1);
    await cerrar(viewModel);
  });

  test('lejosDeDolores avisa cuando estás a más de 3 km del centro', () async {
    final viewModel = await crear();
    gps.c.add(destino(origen, 0, 5000));
    brujula.c.add(0);
    await pumpEventQueue();
    expect(viewModel.lejosDeDolores, true);
    await cerrar(viewModel);
  });

  test('un error de permiso se muestra con mensaje amable', () async {
    final viewModel = await crear();
    gps.c.addError(const PermisoUbicacionException());
    await pumpEventQueue();
    expect(viewModel.error, contains('permiso'));
    await cerrar(viewModel);
  });

  test('un error desconocido no filtra detalles internos', () async {
    final viewModel = await crear();
    brujula.c.addError(StateError('fallo en /sensores/mag.dart'));
    await pumpEventQueue();
    expect(viewModel.error, isNot(contains('/sensores')));
    expect(viewModel.error, contains('inesperado'));
    await cerrar(viewModel);
  });
}
