/// Fuera del navegador (pruebas) las marcas se guardan en memoria.
final _memoria = <String, String>{};

String? leer(String clave) => _memoria[clave];

void guardar(String clave, String? valor) => valor == null ? _memoria.remove(clave) : _memoria[clave] = valor;
