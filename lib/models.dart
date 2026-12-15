enum Categoria {
  escrituras('Escrituras', 'Escrituras públicas'),
  empresas('Empresas', 'Empresas y asociaciones'),
  familia('Familia', 'Familia y sucesiones'),
  poderes('Poderes y cartas', 'Poderes y cartas'),
  certificaciones('Certificaciones', 'Certificaciones'),
  nocontenciosos('No contenciosos', 'Asuntos no contenciosos'),
  vehicular('Vehicular', 'Vehicular');

  const Categoria(this.corto, this.nombre);

  /// Nombre breve, para las pestañas.
  final String corto;

  /// Nombre completo, para tarjetas y detalle.
  final String nombre;
}

class Tramite {
  const Tramite({required this.cat, required this.titulo, required this.desc, required this.req, this.nota});

  final Categoria cat;
  final String titulo;
  final String desc;
  final List<String> req;
  final String? nota;
}
