/// Explicación sencilla de los términos que aparecen en los requisitos.
///
/// Es información general y coincide con lo que responde el asistente
/// (`asistente_conocimiento.dart`). Si cambia un dato aquí, cámbielo también allá.
library;

import 'config.dart';

/// Si se muestra la ayuda "¿Qué significa?" en los requisitos. Mientras no esté publicada,
/// solo se enciende para quien entra con `?vista=explicaciones`.
bool explicacionesVisibles = Config.explicacionesPublicadas;

class Termino {
  const Termino(this.nombre, this.claves, this.que, [this.donde]);

  final String nombre;

  /// Cómo aparece en los requisitos, en minúsculas y sin tildes. Con "=" delante debe ser una palabra completa.
  final List<String> claves;

  /// Qué es, en palabras sencillas.
  final String que;

  /// Dónde se consigue o quién lo hace, si aplica.
  final String? donde;
}

const _sunarp = 'En la oficina de SUNARP (hay una en Sicuani) o en su página web.';

const glosario = <Termino>[
  Termino(
    'Minuta',
    ['minuta'],
    'Documento firmado por las partes y autorizado por un abogado, donde se describe el acto (por ejemplo, una compraventa). '
        'Con ella la notaría extiende la escritura pública.',
    'La redacta un abogado. Si lo necesita, la notaría puede orientarle en su elaboración.',
  ),
  Termino(
    'CRI (Certificado Registral Inmobiliario)',
    ['=cri', 'certificado registral inmobiliario'],
    'Documento de SUNARP que muestra quién es el propietario de un inmueble y si tiene cargas, como una hipoteca o un embargo.',
    _sunarp,
  ),
  Termino('Copia literal', ['copia literal'], 'Copia de todo lo inscrito en la partida de un bien o de una empresa en SUNARP.', _sunarp),
  Termino(
    'Boleta informativa',
    ['boleta informativa'],
    'Documento de SUNARP con los datos de un vehículo y su situación: propietario, características y si tiene cargas.',
    _sunarp,
  ),
  Termino(
    'Vigencia de poder',
    ['vigencia de poder'],
    'Certificado de SUNARP que acredita que un poder inscrito sigue vigente (no fue revocado). Se pide cuando una persona firma '
        'en representación de otra o de una empresa.',
    _sunarp,
  ),
  Termino(
    'Formatos HR y PU',
    ['hr y pu'],
    'Formatos de la declaración del impuesto predial: HR (Hoja Resumen) y PU (Predio Urbano) o PR (Predio Rústico).',
    'Los entrega la municipalidad donde está el inmueble.',
  ),
  Termino(
    'Constancia de no adeudo',
    ['no adeudo'],
    'Documento que acredita que no se debe un impuesto: el predial, por un inmueble, o el vehicular, por un vehículo.',
    'En la municipalidad que cobra ese impuesto (para el predial, la del lugar donde está el inmueble).',
  ),
  Termino(
    'Impuesto de alcabala',
    ['alcabala'],
    'Impuesto que paga el comprador cuando se transfiere un inmueble. Es el 3 % del valor, descontando las primeras 10 UIT, '
        'así que muchas compras de menor valor no lo pagan.',
    'En la municipalidad del lugar donde está el inmueble (en Sicuani, la Municipalidad Provincial de Canchis).',
  ),
  Termino(
    'Impuesto a la renta',
    ['impuesto a la renta'],
    'Impuesto que, en algunos casos, paga el vendedor por la ganancia obtenida al vender un inmueble.',
    'Se declara y paga ante SUNAT.',
  ),
  Termino(
    'Bancarización',
    ['bancariz', 'medio de pago'],
    'Los pagos de S/ 2 000 o US\$ 500 a más deben hacerse a través de un banco (depósito, transferencia, cheque de gerencia u otro '
        'medio bancario). El comprobante es el voucher o la constancia de esa operación.',
  ),
  Termino(
    'Testimonio',
    ['testimonio'],
    'Copia certificada de una escritura pública, con la firma y el sello del notario. Sirve como constancia del acto.',
    'Lo entrega la notaría donde se firmó la escritura.',
  ),
  Termino('Título de propiedad', [
    'titulo de propiedad',
    'titulos de propiedad',
    'titulos de los bienes',
  ], 'Documento que acredita quién es el dueño de un bien; por ejemplo, el testimonio de la escritura con la que lo adquirió.'),
  Termino('Persona jurídica', [
    'persona juridica',
    'personas juridicas',
  ], 'Una empresa, asociación u otra organización inscrita en Registros Públicos. Actúa a través de su representante.'),
  Termino('Otorgante', [
    'otorgante',
    'interviniente',
  ], 'La persona que firma el documento ante el notario; por ejemplo, el vendedor y el comprador en una compraventa.'),
  Termino('Poderdante y apoderado', [
    'poderdante',
    'apoderado',
  ], 'El poderdante es quien da el poder. El apoderado es la persona que lo recibe y actuará en su nombre.'),
  Termino(
    'Declaración jurada',
    ['declaracion jurada', 'declaraciones juradas'],
    'Documento en el que una persona afirma algo bajo su responsabilidad. Si el requisito dice que la redacta la notaría, '
        'no necesita traerla hecha.',
  ),
  Termino(
    'Separación de patrimonios',
    ['separacion de patrimonios'],
    'Régimen del matrimonio en el que cada cónyuge es dueño de sus propios bienes. Debe constar en escritura pública e '
        'inscribirse en SUNARP.',
  ),
  Termino('UIT', [
    '=uit',
  ], 'Unidad Impositiva Tributaria: un valor de referencia que el Estado fija cada año y que se usa para calcular impuestos y límites.'),
  Termino(
    'Detracción del IGV',
    ['detraccion'],
    'Parte del precio que el comprador deposita en la cuenta de detracciones del vendedor, en el Banco de la Nación, como adelanto '
        'de sus impuestos. Se aplica en algunas ventas hechas por empresas.',
  ),
  Termino(
    'Certificado negativo',
    ['certificado negativo', 'certificados negativos', 'certificados registrales negativos'],
    'Documento de SUNARP que acredita que algo no está inscrito; por ejemplo, que no hay una sucesión, un testamento, una unión '
        'de hecho o un gravamen registrado.',
    _sunarp,
  ),
  Termino('Gravamen', ['gravamen', 'gravamenes'], 'Una carga que pesa sobre un bien, como una hipoteca o un embargo.'),
  Termino(
    'Libro de actas',
    ['libro de actas'],
    'Libro donde una empresa o asociación registra sus acuerdos. Debe estar legalizado (certificado) por un notario antes de usarse.',
    'Se legaliza en la notaría: vea el trámite «Apertura y cierre de libros».',
  ),
  Termino(
    'Asiento registral',
    ['asiento registral', 'asiento n'],
    'Cada anotación de la partida de una empresa o de un bien en SUNARP. El asiento N° 01 es el de su constitución o primera inscripción.',
    _sunarp,
  ),
  Termino(
    'Reserva de nombre',
    ['reserva de nombre'],
    'Trámite que separa en SUNARP el nombre elegido para una empresa o asociación mientras se constituye, para que nadie más lo use.',
    _sunarp,
  ),
  Termino(
    'Partidas de nacimiento, matrimonio y defunción',
    ['partida de nacimiento', 'partidas de nacimiento', 'partida de matrimonio', 'partida del matrimonio', 'partida de defuncion'],
    'Actas que acreditan un nacimiento, un matrimonio o una defunción.',
    'En RENIEC o en la municipalidad donde se registró.',
  ),
  Termino(
    'Certificado de inscripción (C4)',
    ['(c4)'],
    'Documento de RENIEC con los datos de identidad de una persona.',
    'En las oficinas de RENIEC.',
  ),
  Termino(
    'Búsqueda catastral',
    ['busqueda catastral'],
    'Certificado de SUNARP que indica si un terreno, según su plano, ya está inscrito o se superpone con otro predio inscrito.',
    _sunarp,
  ),
  Termino(
    'Planos y memoria descriptiva',
    ['memoria descriptiva'],
    'Documentos técnicos que describen un terreno: ubicación, medidas, linderos y área.',
    'Los elabora y firma un ingeniero o arquitecto verificador.',
  ),
  Termino('Colindantes', ['colindantes'], 'Los vecinos cuyos predios limitan con el suyo.'),
];

String _simple(String s) {
  const con = 'áàäâéèëêíìïîóòöôúùüûñ', sin = 'aaaaeeeeiiiioooouuuun';
  final b = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = con.indexOf(c);
    b.write(i >= 0 ? sin[i] : c);
  }
  return b.toString();
}

/// Los términos del glosario que aparecen en [texto] (un requisito), en el orden en que aparecen.
List<Termino> terminosEn(String texto) {
  if (!explicacionesVisibles) return const [];
  final t = _simple(texto);
  final hallados = <(int, Termino)>[];
  for (final termino in glosario) {
    var pos = -1;
    for (final clave in termino.claves) {
      final i = clave.startsWith('=')
          ? RegExp('(^|[^a-z0-9])${RegExp.escape(clave.substring(1))}(\$|[^a-z0-9])').firstMatch(t)?.start ?? -1
          : t.indexOf(clave);
      if (i >= 0 && (pos < 0 || i < pos)) pos = i;
    }
    if (pos >= 0) hallados.add((pos, termino));
  }
  hallados.sort((a, b) => a.$1.compareTo(b.$1));
  return [for (final h in hallados) h.$2];
}
