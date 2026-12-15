enum Categoria {
  escrituras('Escrituras públicas'),
  poderes('Poderes y cartas'),
  legalizaciones('Legalizaciones y certificaciones'),
  nocontenciosos('Asuntos no contenciosos'),
  vehicular('Vehicular');

  const Categoria(this.nombre);
  final String nombre;
}

class Tramite {
  const Tramite({
    required this.cat,
    required this.titulo,
    required this.desc,
    required this.req,
    this.nota,
  });

  final Categoria cat;
  final String titulo;
  final String desc;
  final List<String> req;
  final String? nota;
}
