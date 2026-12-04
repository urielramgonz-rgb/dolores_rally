/// Pregunta de opción múltiple con el índice de su respuesta correcta.
class Pregunta {
  final String texto;
  final List<String> opciones;
  final int correcta;

  const Pregunta(this.texto, this.opciones, this.correcta);

  bool esCorrecta(int opcion) => opcion == correcta;
}

/// Personaje histórico que puede aparecer durante el rally.
class Personaje {
  final String id;
  final String nombre;
  final String emoji;
  final String bio;
  final Pregunta pregunta;

  const Personaje({
    required this.id,
    required this.nombre,
    required this.emoji,
    required this.bio,
    required this.pregunta,
  });
}
