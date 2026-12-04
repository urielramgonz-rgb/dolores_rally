import 'dart:async';

import 'package:dolores_rally/datos/fuentes_simuladas.dart';
import 'package:dolores_rally/dominio/fuentes.dart';
import 'package:dolores_rally/dominio/geo.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ayudas.dart';

void main() {
  test(
    'la posición simulada emite el punto inicial y permite caminar',
    () async {
      final posicion = PosicionSimulada(origen);
      expect(posicion, isA<FuentePosicion>());
      final eventos = StreamIterator(posicion.posiciones);

      expect(await eventos.moveNext(), isTrue);
      expect(eventos.current.lat, origen.lat);
      final siguiente = eventos.moveNext();
      await Future<void>.delayed(Duration.zero);
      posicion.avanzar(0, 10);
      expect(await siguiente, isTrue);
      expect(distanciaMetros(origen, eventos.current), closeTo(10, 0.01));

      await eventos.cancel();
      await posicion.cerrar();
    },
  );

  test('una distancia negativa simula caminar hacia atrás', () async {
    final posicion = PosicionSimulada(origen);
    final eventos = StreamIterator(posicion.posiciones);
    await eventos.moveNext();
    final siguiente = eventos.moveNext();
    await Future<void>.delayed(Duration.zero);
    posicion.avanzar(0, -10);
    expect(await siguiente, isTrue);
    expect(distanciaMetros(origen, eventos.current), closeTo(10, 0.01));
    expect(rumboGrados(origen, eventos.current), closeTo(180, 0.01));

    await eventos.cancel();
    await posicion.cerrar();
  });

  test('la brújula simulada conserva el último rumbo y emite giros', () async {
    final brujula = BrujulaSimulada();
    expect(brujula, isA<FuenteBrujula>());
    final eventos = StreamIterator(brujula.rumbos);

    expect(await eventos.moveNext(), isTrue);
    expect(eventos.current, 0);
    final siguiente = eventos.moveNext();
    await Future<void>.delayed(Duration.zero);
    brujula.girar(90);
    expect(await siguiente, isTrue);
    expect(eventos.current, 90);

    await eventos.cancel();
    await brujula.cerrar();
  });
}
