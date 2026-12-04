# Rally de la Independencia AR
1. **Ronda 0 — Preparación**
   - Dependencias del manual instaladas: `camera`, `geolocator`, `flutter_compass` y `shared_preferences`.
   - Permisos de cámara y ubicación para Android e iOS.
   - Análisis inicial sin problemas.

2. **Ronda 1 — Diseño del juego**
   - Reglas, objetivo, temperaturas, privacidad y seguridad: [diseño del juego](docs/diseno.md).

3. **Ronda 2 — Geometría y coordenadas**
   - Rojo: pruebas escritas antes de `geo.dart`.

     ![Ronda 2, rojo: geometría](docs/evidencias/ronda-02/rojo.png)

   - Verde: siete pruebas aprobadas.

     ![Ronda 2, verde: geometría](docs/evidencias/ronda-02/verde.png)

4. **Ronda 3 — Personajes y preguntas**
   - Modelo inmutable `Pregunta`/`Personaje` y catálogo de seis personajes.

5. **Ronda 4 — Apariciones aleatorias**
   - Rojo: prueba del generador antes de implementarlo.

     ![Ronda 4, rojo: apariciones](docs/evidencias/ronda-04/rojo.png)

   - Verde: cinco pruebas aprobadas, incluidas semilla repetible y distribución por cuadrantes.

     ![Ronda 4, verde: apariciones](docs/evidencias/ronda-04/verde.png)

6. **Ronda 5 — Radar y temperatura**
   - Rojo: orientación y umbrales antes de implementar `radar.dart`.

     ![Ronda 5, rojo: radar](docs/evidencias/ronda-05/rojo.png)

   - Verde: siete pruebas aprobadas.

     ![Ronda 5, verde: radar](docs/evidencias/ronda-05/verde.png)

7. **Ronda 6 — Motor de realidad aumentada**
   - Rojo: visibilidad, cruce del norte, escala y distancia máxima.

     ![Ronda 6, rojo: motor AR](docs/evidencias/ronda-06/rojo.png)

   - Verde: cinco pruebas aprobadas.

     ![Ronda 6, verde: motor AR](docs/evidencias/ronda-06/verde.png)

8. **Ronda 7 — Reglas de la partida**
   - Rojo: diez reglas de captura, puntos, intentos, huida y restauración.

     ![Ronda 7, rojo: partida](docs/evidencias/ronda-07/rojo.png)

   - Verde: diez pruebas aprobadas.

     ![Ronda 7, verde: partida](docs/evidencias/ronda-07/verde.png)

9. **Ronda 8 — Álbum y almacenamiento**
   - Rojo: contrato de almacenamiento todavía ausente.

     ![Ronda 8, rojo: almacenamiento](docs/evidencias/ronda-08/rojo.png)

   - Verde: cuatro pruebas aprobadas para memoria y preferencias locales.

     ![Ronda 8, verde: almacenamiento](docs/evidencias/ronda-08/verde.png)

10. **Ronda 9 — GPS y brújula reales y simulados**
    - Rojo: contratos y simuladores antes de implementarlos.

      ![Ronda 9, rojo: fuentes](docs/evidencias/ronda-09/rojo.png)

    - Verde: tres pruebas aprobadas para caminar, retroceder y girar en modo demo.

      ![Ronda 9, verde: fuentes](docs/evidencias/ronda-09/verde.png)

11. **Ronda 10 — ViewModel del juego**
    - Rojo: pruebas de sensores, cálculo, captura, persistencia y errores.

      ![Ronda 10, rojo: ViewModel](docs/evidencias/ronda-10/rojo.png)

    - Verde: nueve pruebas aprobadas.

      ![Ronda 10, verde: ViewModel](docs/evidencias/ronda-10/verde.png)

12. **Ronda 11 — Pantallas**
    - Rojo: pruebas del inicio, modo demo y álbum antes de crear las pantallas.

      ![Ronda 11, rojo: presentación](docs/evidencias/ronda-11/rojo.png)

    - Verde: tres pruebas de widgets aprobadas.

      ![Ronda 11, verde: presentación](docs/evidencias/ronda-11/verde.png)

      <img width="950" height="1107" alt="image" src="https://github.com/user-attachments/assets/8d726c83-7517-47df-b7ca-2dae0886020f" />

