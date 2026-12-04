import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dolores_rally/dominio/almacen.dart';
import 'package:dolores_rally/dominio/catalogo.dart';
import 'package:dolores_rally/presentacion/pantalla_coleccion.dart';
import 'package:dolores_rally/presentacion/pantalla_inicio.dart';
import 'package:dolores_rally/presentacion/pantalla_rally.dart';

void main() {
  testWidgets(
    'inicio presenta el objetivo, el modo demo y el aviso de seguridad',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: PantallaInicio()));

      expect(find.text('Rally de la Independencia AR'), findsOneWidget);
      expect(
        find.text('Atrapa a los personajes escondidos en Dolores Hidalgo'),
        findsOneWidget,
      );
      expect(find.text('Modo demo (salón de clases)'), findsOneWidget);
      expect(find.textContaining('cuida tu paso'), findsOneWidget);
    },
  );

  testWidgets('el botón de demo abre la pantalla de rally', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PantallaInicio()));
    await tester.tap(find.text('Modo demo (salón de clases)'));
    await tester.pumpAndSettle();

    expect(find.byType(PantallaRally), findsOneWidget);
    expect(find.text('Gira'), findsOneWidget);
    expect(find.text('Avanzar 10 m'), findsOneWidget);
  });

  testWidgets(
    'el álbum muestra el progreso y distingue personajes pendientes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(1080, 2400);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final almacen = AlmacenMemoria();
      await almacen.guardarCapturados({'hidalgo'});
      await almacen.guardarMejorPuntaje(100);
      await tester.pumpWidget(
        MaterialApp(
          home: PantallaColeccion(almacen: almacen, personajes: personajes),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mi álbum'), findsOneWidget);
      expect(find.textContaining('1/6'), findsOneWidget);
      expect(find.textContaining('Mejor puntaje: 100'), findsOneWidget);
      expect(find.text('Miguel Hidalgo'), findsOneWidget);
      expect(find.text('Por descubrir'), findsNWidgets(5));
    },
  );
}
