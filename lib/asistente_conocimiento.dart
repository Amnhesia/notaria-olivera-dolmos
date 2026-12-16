part of 'asistente_logica.dart';

/// Conocimiento general del asistente: respuestas a dudas frecuentes sobre trámites notariales y
/// registrales, y los pasos de cada trámite. Es información general y pública: nunca datos
/// personales del notario, del equipo ni de otras personas.

class _Tema {
  const _Tema(this.grupos, this.texto, {this.lista = const [], this.pie, this.acciones = const [], this.conTramite = true});

  /// La consulta debe tener al menos una clave de cada grupo.
  final List<List<String>> grupos;
  final String texto;
  final List<String> lista;
  final String? pie;
  final List<Accion> acciones;

  /// Si la consulta nombra un trámite, ofrecer sus requisitos (no en temas conceptuales).
  final bool conTramite;
}

const _wa = Accion('Consultar por WhatsApp', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral);
const _mapa = Accion('Ver en el mapa', TipoAccion.irSeccion, seccion: Seccion.ubicacion);

/// Pedidos de datos personales: se responden siempre con los canales oficiales.
const _privacidad = <_Tema>[
  _Tema(
    [
      [
        'numero personal',
        'celular personal',
        'telefono personal',
        'correo personal',
        'whatsapp personal',
        'direccion personal',
        'donde vive',
        'casa del notario',
        'domicilio del notario',
        'dni del notario',
        'edad del notario',
        'esposa del notario',
        'familia del notario',
        'hijos del notario',
        'sueldo',
        'datos personales del',
        'vida personal',
        'numero del notario',
        'celular del notario',
        'whatsapp del notario',
        'correo del notario',
        'facebook del notario',
        'redes del notario',
        'cuantos anos tiene',
      ],
    ],
    'Por respeto a la privacidad, no compartimos datos personales del notario ni de nuestro equipo. Para cualquier consulta puede '
    'usar los canales oficiales de la notaría: WhatsApp **${Config.whatsappVisible}** y teléfono **${Config.telefonoVisible}**.',
    acciones: [_wa, Accion('Llamar', TipoAccion.llamar)],
  ),
  _Tema(
    [
      [
        'datos de otra persona',
        'datos de un tercero',
        'datos de mi',
        'informacion de otra persona',
        'informacion de un tercero',
        'informacion de mi vecino',
        'quien es el dueno',
        'quien es el propietario',
        'a nombre de quien',
        'quien compro',
        'quien vendio',
        'que tramites hizo',
        'que tramite hizo',
        'tramites de otra persona',
        'tramite de otra persona',
        'escritura de otra persona',
        'testamento de mi',
        'testamento de otra',
        'que dice el testamento',
        'contenido del testamento',
      ],
    ],
    'Por reserva y protección de datos personales, no brindamos por este medio información de otras personas ni de sus trámites. '
    'Si usted es parte de un trámite y necesita una copia o información, escríbanos por WhatsApp y le indicamos cómo solicitarla.',
    acciones: [_wa],
  ),
];

const _temas = <_Tema>[
  // ── Costos, tasas e impuestos ──
  _Tema(
    [
      ['sunarp', 'registros publicos', 'inscrib', 'inscrip'],
      ['demora', 'tarda', 'plazo', 'cuanto tiempo', 'cuantos dias', 'dias habiles', 'cuando estara', 'cuando sale', 'cuanto dura'],
    ],
    'El plazo de inscripción lo determina SUNARP. Normalmente toma algunos días hábiles, y puede extenderse si el título es observado '
    'o si falta pagar algún derecho.',
    pie: 'Una vez presentado, puede seguir el estado de su título con el servicio **Síguelo** de SUNARP, usando el número de título.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        '=tasa',
        'tasas',
        'derecho registral',
        'derechos registrales',
        'pago registral',
        'pagos registrales',
        'sunarp',
        'registros publicos',
        'inscrib',
        'inscrip',
      ],
      [
        '=tasa',
        'tasas',
        'derecho',
        'paga',
        'pago',
        'cuesta',
        'costo',
        'cobra',
        'monto',
        'cuanto se',
        'cuanto es',
        'cuanto sale',
        'precio',
        'incluye',
        'aparte',
        'arancel',
      ],
    ],
    'Sí. Además de los honorarios de la notaría, la inscripción en SUNARP tiene su propio costo, llamado **derechos registrales** '
    '(o tasas registrales). Lo fija SUNARP según el tipo de acto y, en algunos casos, según el valor del bien.',
    pie:
        'En trámites como la transferencia vehicular o las escrituras, la notaría puede encargarse de presentar el título a SUNARP '
        'y de pagar esos derechos por usted. Le indicamos el monto exacto al revisar su caso.',
    acciones: [Accion('Consultar el monto', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral)],
  ),
  _Tema(
    [
      [
        'quien paga',
        'quien asume',
        'quien cubre',
        'quien corre',
        'lo paga el',
        'comprador o vendedor',
        'vendedor o comprador',
        'paga el comprador',
        'paga el vendedor',
      ],
    ],
    'Las partes pueden acordarlo libremente. En la práctica, en una compraventa los gastos notariales y registrales suelen correr por '
    'cuenta del comprador. El **impuesto de alcabala** lo paga el comprador y el **impuesto a la renta**, si corresponde, el vendedor.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'gastos',
        'que incluye',
        'desglose',
        'conceptos',
        'que se paga',
        'que pagos',
        'costo total',
        'todo incluido',
        'en total',
        'que mas se paga',
        'pagos adicionales',
        'costos adicionales',
      ],
    ],
    'En general, un trámite notarial puede tener estos costos:',
    lista: [
      'Honorarios de la notaría, según el trámite y el valor del acto.',
      'Derechos registrales de SUNARP, si el acto se inscribe.',
      'Impuestos que correspondan; por ejemplo, en la venta de inmuebles, la alcabala (comprador) y el impuesto a la renta (vendedor).',
      'Documentos previos, como certificados de SUNARP o de la municipalidad.',
    ],
    pie: 'Escríbanos con su trámite y le damos un presupuesto detallado.',
    acciones: [Accion('Pedir presupuesto', TipoAccion.whatsapp, principal: true, mensaje: Config.mensajeGeneral)],
  ),
  _Tema(
    [
      ['impuesto', 'tributo', '=sat'],
      ['vehicul', 'carro', '=auto', '=autos', 'moto', 'camioneta', 'camion', 'bus'],
    ],
    'El **impuesto vehicular** lo pagan los propietarios de autos, camionetas, camiones y buses durante los tres primeros años desde '
    'su primera inscripción. Para transferir el vehículo, si corresponde, se acredita que no hay deuda de ese impuesto.',
    pie: 'La alcabala solo se paga en la transferencia de inmuebles, no de vehículos.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['impuesto', 'tributo'],
      [
        'vend',
        'venta',
        'compraventa',
        'compr',
        'inmueble',
        'casa',
        'terreno',
        'lote',
        'departamento',
        'predio',
        'transferir',
        'transferencia',
      ],
    ],
    'En la venta de un inmueble suelen revisarse estos impuestos:',
    lista: [
      '**Alcabala**: la paga el comprador en la municipalidad provincial; es el 3 % del valor, descontando las primeras 10 UIT.',
      '**Impuesto a la renta**: lo paga el vendedor si obtiene ganancia y adquirió el inmueble desde 2004 (salvo su casa habitación, '
          'según las condiciones de SUNAT).',
      '**Impuesto predial**: el vendedor debe estar al día en la municipalidad.',
    ],
    pie: 'La notaría verifica estos pagos, si corresponden, antes de la firma. Consúltenos su caso.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['alcabala'],
    ],
    'El **impuesto de alcabala** se paga cuando se transfiere un inmueble. Lo paga el **comprador** en la municipalidad provincial '
    '(aquí, la Municipalidad Provincial de Canchis). Es el 3 % del valor del inmueble, descontando las primeras 10 UIT, así que '
    'muchas compras de menor valor no lo pagan.',
    pie: 'La notaría verifica que se haya pagado, si corresponde, antes de extender la escritura.',
    acciones: [_wa, _mapa],
  ),
  _Tema(
    [
      ['renta', 'ganancia'],
      ['impuesto', 'paga', 'pago', 'vend', 'venta', 'sunat'],
    ],
    'Cuando una persona vende un inmueble con ganancia, puede corresponderle pagar **impuesto a la renta** (en personas naturales, '
    'el 5 % de la ganancia) si lo adquirió desde el 1 de enero de 2004. Por lo general no se paga si es su casa habitación, según '
    'las condiciones que establece SUNAT.',
    pie: 'Lo paga el vendedor y la notaría verifica el pago antes de la firma. Consúltenos su caso.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['predial', 'autovaluo', 'hoja resumen', '=hr', '=pu', 'arbitrios'],
    ],
    'El **impuesto predial** se paga cada año a la municipalidad. Para vender o transferir un inmueble se suele pedir la constancia de '
    'no adeudo y los formatos **HR** (Hoja Resumen) y **PU** (Predio Urbano) o **PR** (Predio Rústico) del año, que entrega la '
    'municipalidad.',
    acciones: [_wa, _mapa],
  ),
  _Tema(
    [
      [
        'bancariz',
        'cheque de gerencia',
        'deposito en cuenta',
        'transferencia bancaria',
        'medio de pago',
        'pago por banco',
        'pagar por banco',
        'pagar en efectivo el precio',
      ],
    ],
    'Por la ley de bancarización, los pagos de **S/ 2 000 o US\$ 500 a más** deben hacerse a través de bancos (depósito, transferencia, '
    'cheque de gerencia u otro medio bancario). En compraventas y transferencias, el medio de pago se indica en la escritura o el acta '
    'y se presenta el comprobante.',
    acciones: [_wa],
  ),

  // ── SUNARP ──
  _Tema(
    [
      ['siguelo', 'seguimiento', 'estado de mi', 'estado del titulo', 'como va mi', 'ya esta listo', 'ya se inscribio', 'numero de titulo'],
    ],
    'Si su título ya fue presentado a SUNARP, puede ver su estado con el servicio **Síguelo** de SUNARP, usando el número de título. '
    'Para saber cómo va su trámite en la notaría, escríbanos por WhatsApp indicando el trámite.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['sunarp', 'registros publicos', 'inscrib', 'inscrip', 'registrar'],
      [
        'quien',
        'ustedes',
        'encargan',
        'hacen la',
        'tramitan',
        'la notaria',
        'yo mismo',
        'tengo que ir',
        'debo ir',
        'envian',
        'presentan',
        'mandan',
      ],
    ],
    'Sí. Después de la firma, la notaría puede presentar el título (parte notarial) a SUNARP para su inscripción; en muchos casos se '
    'envía de forma electrónica. Los derechos registrales se pagan aparte y le indicamos el monto al revisar su caso.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['observ', 'tacha', 'tachado', 'rechaz'],
      ['sunarp', 'registr', 'titulo', 'inscrip'],
    ],
    'Si SUNARP **observa** un título, indica qué falta corregir o completar, y hay un plazo para subsanarlo. Si el trámite se hizo en '
    'esta notaría, escríbanos con el número de título y le orientamos.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'copia literal',
        'partida registral',
        'partida electronica',
        'certificado literal',
        'certificado de gravamen',
        'certificado registral',
        '=cri',
        'busqueda de propiedad',
        'gravamen',
      ],
    ],
    'La **copia literal** de una partida, el **Certificado Registral Inmobiliario (CRI)** y los certificados de gravamen los emite '
    'SUNARP. Se piden en su oficina (en Sicuani) o en su página web. Muestran quién es el propietario y si el bien tiene cargas.',
    acciones: [_mapa],
  ),
  _Tema(
    [
      [
        'partida de nacimiento',
        'partida de matrimonio',
        'partida de defuncion',
        'acta de nacimiento',
        'acta de matrimonio',
        'acta de defuncion',
        'certificado de defuncion',
      ],
    ],
    'Las partidas o actas de nacimiento, matrimonio y defunción se piden en **RENIEC** o en la municipalidad donde se registraron. '
    'Para los trámites notariales se suelen pedir actualizadas.',
    acciones: [_mapa],
  ),
  _Tema(
    [
      ['boleta informativa'],
    ],
    'La **boleta informativa** del vehículo la emite SUNARP y muestra sus datos y su situación: propietario, características y si tiene '
    'cargas o gravámenes. Se pide en SUNARP o en su página web, y conviene revisarla antes de comprar.',
    acciones: [_mapa],
  ),
  _Tema(
    [
      ['vigencia de poder', 'vigencia del poder', 'vigencia de poderes'],
    ],
    'La **vigencia de poder** es un certificado de SUNARP que acredita que un poder inscrito sigue vigente (no fue revocado). Se pide '
    'cuando una persona firma en representación de otra o de una empresa.',
    acciones: [_mapa],
  ),

  // ── Qué es… ──
  _Tema(
    [
      ['parte notarial', 'partes notariales', 'que es el parte', 'que es un parte', 'parte registral'],
    ],
    'El **parte notarial** es la copia de la escritura (o del acta) que la notaría envía a SUNARP para que el acto se inscriba. Hoy, en '
    'muchos casos, se envía de forma electrónica.',
    conTramite: false,
  ),
  _Tema(
    [
      [
        'copia de escritura',
        'copia de una escritura',
        'copia de mi escritura',
        'copia de la escritura',
        'escritura antigua',
        'perdi mi escritura',
        'perdi la escritura',
        'perdi el testimonio',
        'perdi mi testimonio',
        'nuevo testimonio',
        'otro testimonio',
        'duplicado de escritura',
        'copia del testimonio',
      ],
    ],
    'Puede pedir una copia certificada (testimonio) de una escritura otorgada en esta notaría. Escríbanos por WhatsApp con los datos '
    'del acto: nombres de los otorgantes y fecha aproximada. Si la escritura es de otra notaría, se pide en esa notaría o, si ya no '
    'funciona, en el archivo que conserva sus registros.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['testimonio'],
    ],
    'El **testimonio** es la copia certificada de la escritura pública que se entrega a los otorgantes. Lleva la firma y el sello del '
    'notario y sirve como constancia del acto.',
    conTramite: false,
  ),
  _Tema(
    [
      ['minuta'],
      ['que es', 'para que sirve', 'significa', 'diferencia'],
    ],
    'La **minuta** es el documento previo, firmado por las partes y autorizado por un abogado, donde se describe el acto (por ejemplo, '
    'una compraventa). Con ella la notaría extiende la escritura pública. Si lo necesita, podemos orientarle en su elaboración.',
    acciones: [_wa],
    conTramite: false,
  ),
  _Tema(
    [
      ['compra venta', 'compraventa', 'escritura', 'minuta', 'contrato privado', 'documento privado'],
      ['diferencia', 'mejor', 'vale igual', 'es valido', 'tiene validez', 'sirve un contrato', 'sirve el contrato', 'basta con'],
    ],
    'Un contrato privado es válido entre las partes, pero **no se puede inscribir en SUNARP** ni oponer a terceros. Con la '
    '**escritura pública** el acto queda con fe notarial, se conserva en la notaría y se inscribe, lo que protege su propiedad.',
    acciones: [_wa],
    conTramite: false,
  ),

  // ── Personas y firma ──
  _Tema(
    [
      ['escritura'],
      ['que es', 'para que sirve', 'significa', 'diferencia', 'por que es importante'],
    ],
    'La **escritura pública** es el documento que el notario extiende en su registro oficial (protocolo) con la voluntad de las partes. '
    'Da fe pública del acto, se conserva en la notaría y permite inscribirlo en SUNARP.',
    conTramite: false,
  ),
  _Tema(
    [
      [
        'que es sunarp',
        'que es la sunarp',
        'para que sirve sunarp',
        'para que sirve la sunarp',
        'que son los registros publicos',
        'que es registros publicos',
      ],
    ],
    '**SUNARP** (Superintendencia Nacional de los Registros Públicos) es la entidad que inscribe y publica la propiedad de inmuebles '
    'y vehículos, las empresas, los poderes y otros actos. La notaría prepara el documento y SUNARP lo inscribe.',
    acciones: [_mapa],
    conTramite: false,
  ),
  _Tema(
    [
      [
        'que hace un notario',
        'que hace el notario',
        'que hace una notaria',
        'para que sirve un notario',
        'para que sirve una notaria',
        'funcion del notario',
        'funciones del notario',
        'que es un notario',
        'que es una notaria',
      ],
    ],
    'El **notario** es un profesional del derecho que da fe pública: comprueba la identidad y la voluntad de las personas y deja '
    'constancia de sus actos en documentos con plena validez legal (escrituras, actas, certificaciones). Así sus trámites quedan '
    'seguros y se pueden inscribir en SUNARP.',
    acciones: [Accion('Ver trámites', TipoAccion.irSeccion, seccion: Seccion.tramites)],
    conTramite: false,
  ),
  _Tema(
    [
      ['apostill'],
    ],
    'La **apostilla** la otorga el Ministerio de Relaciones Exteriores (Cancillería) para que un documento peruano tenga validez en '
    'otro país. Si se trata de un documento notarial, consúltenos antes y le indicamos los pasos previos.',
    acciones: [_wa],
    conTramite: false,
  ),
  _Tema(
    [
      ['abogado', 'abogada'],
      [
        'necesito',
        'necesita',
        'requiere',
        'hace falta',
        'obligatorio',
        'debo',
        'tengo que',
        'firma de',
        'llevar',
        'sin abogado',
        'es necesario',
      ],
    ],
    'Depende del trámite:',
    lista: [
      '**Con firma de abogado**: escrituras con minuta (compraventa, donación, anticipo, constitución de empresa, etc.) y asuntos no '
          'contenciosos (sucesión intestada, prescripción adquisitiva, rectificaciones).',
      '**Sin abogado**: legalización de firmas, copias certificadas, cartas notariales, poderes, permisos de viaje y transferencias '
          'vehiculares.',
    ],
    pie: 'Si lo necesita, podemos orientarle con la minuta.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['esposa', 'esposo', 'conyuge', 'casado', 'casada', 'mi pareja', 'mi senora', 'mi marido', 'mi mujer'],
      [
        'firmar',
        'firma',
        'firme',
        'intervenir',
        'participar',
        'presente',
        'venir',
        'autoriz',
        'consentimiento',
        'sin mi',
        'sin ella',
        'sin el',
      ],
    ],
    'Si el bien se adquirió durante el matrimonio, pertenece a la sociedad conyugal y **ambos esposos deben intervenir y firmar**. No es '
    'necesario si tienen separación de patrimonios inscrita o si el bien es propio de uno de ellos. Si su cónyuge no puede venir, '
    'puede otorgarle un poder.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'ambas partes',
        'los dos tenemos',
        'las dos partes',
        'tengo que ir',
        'tenemos que ir',
        'tienen que ir',
        'debo ir',
        'ir personalmente',
        'en persona',
        'presencial',
        'tienen que estar',
        'deben estar',
        'misma hora',
        'mismo dia',
        'tengo que estar',
      ],
    ],
    'Las personas que otorgan el acto deben firmar personalmente ante el notario, con su DNI. No es necesario que vengan a la misma '
    'hora: se puede coordinar. Si alguien no puede venir, puede actuar mediante un apoderado con poder vigente.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['virtual', 'en linea', 'online', 'a distancia', 'por internet', 'videollamada', 'remoto', 'remota', 'desde mi casa'],
    ],
    'La firma de los actos notariales es presencial, ante el notario. Lo que sí puede hacer a distancia es enviarnos sus documentos por '
    'WhatsApp para una revisión previa y coordinar la fecha de firma.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'a domicilio',
        'a mi casa',
        'a su casa',
        'venir a mi',
        'vengan a',
        'hospital',
        'clinica',
        'enfermo',
        'enferma',
        'postrado',
        'postrada',
        'no puede caminar',
        'silla de ruedas',
        'no puede movilizarse',
        'no puede salir',
        'adulto mayor',
        'muy anciano',
        'muy anciana',
      ],
    ],
    'Si la persona no puede acudir por salud o edad, el notario puede trasladarse a su domicilio o centro de salud, previa coordinación '
    'y según disponibilidad. Escríbanos para coordinar.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'no sabe firmar',
        'no sabe leer',
        'no sabe escribir',
        'analfabet',
        'firma a ruego',
        'solo huella',
        'con huella',
        'no puede firmar por',
      ],
    ],
    'Si una persona no sabe o no puede firmar, otra persona firma **a su ruego** y ella imprime su huella digital, ante el notario. En '
    'esos casos conviene coordinar antes con nosotros.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['=dni', 'documento de identidad'],
      [
        'vencido',
        'caducado',
        'caduco',
        'perdi',
        'perdido',
        'robaron',
        '=robo',
        'no tengo',
        'renovar',
        'duplicado',
        'sin dni',
        'original',
        'tramite',
      ],
    ],
    'Para firmar se necesita el **DNI original y vigente**; la notaría verifica la identidad con RENIEC. Si su DNI está vencido o lo '
    'perdió, primero renuévelo o pida el duplicado en RENIEC.',
    acciones: [_mapa],
  ),
  _Tema(
    [
      ['biometr', 'huella digital', 'verificacion de identidad', 'suplantacion'],
    ],
    'Para su seguridad, la notaría verifica la identidad de cada otorgante con su DNI y la consulta biométrica de huella ante RENIEC. '
    'Así se evitan suplantaciones.',
    conTramite: false,
  ),
  _Tema(
    [
      ['quechua', 'aymara', '=ingles', 'en que idioma', 'en que idiomas'],
    ],
    'Escríbanos por WhatsApp y le indicamos cómo podemos atenderle en su idioma. Si hace falta, el trámite puede realizarse con la '
    'participación de un intérprete.',
    acciones: [_wa],
  ),
  _Tema(
    [
      [
        'soy extranjero',
        'soy extranjera',
        'los extranjeros',
        'un extranjero',
        'una extranjera',
        'persona extranjera',
        'ciudadano extranjero',
        'carne de extranjeria',
        'pasaporte',
        'interprete',
        'traductor',
        'no hablo espanol',
        'no habla espanol',
        'otro idioma',
      ],
    ],
    'Las personas extranjeras pueden realizar trámites con su **carné de extranjería o pasaporte** vigente. Si no dominan el español, '
    'deben venir con un intérprete.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['menor de edad', 'menores de edad', 'mi hijo menor', 'mi hija menor', 'hijos menores', 'un menor'],
      ['vend', 'venta', 'compraventa', 'disponer', 'inmueble', 'casa', 'terreno', 'bien', 'bienes', 'propiedad', 'herencia'],
    ],
    'Para vender o disponer de bienes de un menor de edad se necesita **autorización judicial** previa. Consúltenos su caso y le '
    'orientamos.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['testigo', 'testigos'],
    ],
    'Algunos actos requieren testigos; por ejemplo, el **testamento por escritura pública** necesita dos. Los testigos deben ser '
    'mayores de edad, venir con su DNI y no ser parientes cercanos del otorgante ni tener interés en el acto.',
    acciones: [_wa],
  ),

  // ── Bienes con cargas ──
  _Tema(
    [
      ['papeleta', 'papeletas', 'multa', 'multas'],
    ],
    'Antes de transferir un vehículo le recomendamos revisar si tiene papeletas o multas pendientes, y si figura alguna carga en su '
    'boleta informativa de SUNARP. Consúltenos su caso y le orientamos.',
    acciones: [_wa],
  ),
  _Tema(
    [
      ['embargo', 'embargado', 'hipotecado', 'con hipoteca', 'tiene hipoteca', 'tiene una hipoteca', 'tiene deuda', 'cargas'],
    ],
    'Si el inmueble o el vehículo tiene hipoteca, embargo u otra carga, aparece en el certificado de SUNARP (CRI o boleta informativa). '
    'En muchos casos se puede transferir igual, siempre que el comprador lo sepa; también se puede levantar la carga antes. '
    'Consúltenos su caso.',
    acciones: [_wa],
  ),
];

// ─────────────────────────── Procedimientos ───────────────────────────

const _pasosEscritura = [
  'Revisión previa de sus documentos (puede enviárnoslos por WhatsApp).',
  'Elaboración de la minuta (cuando el acto la requiere), firmada por las partes y un abogado.',
  'Pago de los impuestos que correspondan (en la venta de inmuebles, alcabala y renta) y, si hay un precio, acreditación del medio de pago.',
  'La notaría extiende la escritura pública y las partes la firman con su DNI.',
  'La notaría presenta el parte a SUNARP para su inscripción y le entrega su testimonio.',
];

const _pasosPorTramite = <String, List<String>>{
  'Transferencia vehicular': [
    'Revisión previa de la boleta informativa del vehículo y de los documentos (puede enviárnoslos por WhatsApp).',
    'Comprador y vendedor (y sus cónyuges, si corresponde) vienen con su DNI y se verifica su identidad.',
    'Se acredita el pago del precio (con medio bancario si es de S/ 2 000 o US\$ 500 a más) y, si corresponde, el no adeudo del '
        'impuesto vehicular.',
    'La notaría extiende el acta de transferencia vehicular y las partes la firman.',
    'La notaría envía el parte a SUNARP. Una vez inscrita la transferencia, se emite la nueva tarjeta de identificación vehicular a '
        'nombre del comprador.',
  ],
  'Compraventa de inmueble': _pasosEscritura,
  'Sucesión intestada': [
    'Se presenta la solicitud con firma de abogado y los documentos (partida de defunción y partidas de los herederos).',
    'La notaría anota la solicitud en el Registro de Sucesiones de SUNARP.',
    'Se publica un aviso en el diario oficial El Peruano y en otro diario.',
    'Pasados 15 días hábiles desde la publicación, si no hay oposición, la notaría declara a los herederos mediante acta notarial.',
    'Se envían los partes a SUNARP para inscribir a los herederos.',
  ],
  'Testamento': [
    'Comuníquese con nosotros o acérquese a la notaría: el testamento se otorga en persona y en un solo acto.',
    'El testador viene con su DNI y dos testigos (mayores de edad, sin parentesco cercano ni interés en el testamento).',
    'El testador expresa su voluntad y la notaría redacta el testamento en escritura pública.',
    'Se lee y lo firman el testador, los testigos y el notario.',
    'La notaría lo inscribe en el Registro de Testamentos de SUNARP. Su contenido es reservado.',
  ],
  'Constitución de sociedades': [
    'Reserva del nombre de la empresa en SUNARP.',
    'Elaboración de la minuta con el pacto social y el estatuto, con firma de abogado.',
    'Aporte del capital: depósito en un banco o inventario de los bienes aportados.',
    'Los socios firman la escritura pública de constitución.',
    'Inscripción en el Registro de Personas Jurídicas de SUNARP y, luego, obtención del RUC en SUNAT.',
  ],
  'Constitución de E.I.R.L.': [
    'Reserva del nombre de la empresa en SUNARP.',
    'Elaboración de la minuta con el estatuto, con firma de abogado.',
    'Aporte del capital: depósito en un banco o inventario de los bienes aportados.',
    'El titular firma la escritura pública de constitución.',
    'Inscripción en el Registro de Personas Jurídicas de SUNARP y, luego, obtención del RUC en SUNAT.',
  ],
  'Poder por escritura pública': [
    'El otorgante viene con su DNI y los datos del apoderado (nombre y DNI).',
    'Indica las facultades que quiere otorgar; la notaría redacta el poder.',
    'El otorgante firma la escritura pública.',
    'Si el poder se usará para actos que se inscriben, la notaría lo presenta a SUNARP para su inscripción.',
  ],
  'Carta poder con firma legalizada': [
    'Traiga la carta poder redactada, sin firmar.',
    'Firme ante el notario presentando su DNI.',
    'La notaría certifica su firma y se la entrega, por lo general en el momento.',
  ],
  'Carta notarial': [
    'Traiga la carta en original y copias, con la dirección completa del destinatario.',
    'La notaría la entrega en el domicilio indicado.',
    'Se deja constancia de la entrega (o de lo ocurrido si no se pudo entregar).',
    'Usted recibe su copia con la certificación notarial.',
  ],
  'Certificación de firmas': [
    'Traiga el documento sin firmar.',
    'Firme ante el notario presentando su DNI.',
    'La notaría certifica la firma, por lo general en el momento.',
  ],
  'Certificación de copias': [
    'Traiga el documento original y la copia que desea certificar.',
    'La notaría compara la copia con el original.',
    'Se certifica la copia, por lo general en el momento.',
  ],
  'Viaje de menor al exterior': [
    'Viene el padre o la madre que autoriza (o ambos), con su DNI y la partida de nacimiento o el DNI del menor.',
    'Indique el destino, las fechas y con quién viaja el menor.',
    'La notaría redacta el permiso notarial de viaje y los padres lo firman.',
    'Se le entrega el permiso, que presentará en Migraciones.',
  ],
  'Viaje de menor al interior del país': [
    'Viene el padre o la madre que autoriza (o ambos), con su DNI y la partida de nacimiento o el DNI del menor.',
    'Indique el destino, las fechas y con quién viaja el menor.',
    'La notaría redacta el permiso notarial de viaje y los padres lo firman.',
    'Se le entrega el permiso para el viaje.',
  ],
  'Separación convencional y divorcio': [
    'Ambos cónyuges presentan la solicitud firmada con los documentos requeridos.',
    'La notaría cita a una audiencia, donde los cónyuges ratifican su decisión.',
    'El notario declara la separación convencional.',
    'Pasados dos meses, cualquiera de los cónyuges puede pedir el divorcio, que el notario declara.',
    'Se inscribe en SUNARP y se comunica a RENIEC.',
  ],
  'Reconocimiento de unión de hecho': [
    'Ambos convivientes presentan la solicitud con firma de abogado y los documentos (incluida la declaración de dos testigos).',
    'Se publica un extracto de la solicitud en los diarios.',
    'Pasados 15 días hábiles sin oposición, la notaría extiende la escritura pública de reconocimiento.',
    'Se inscribe en el Registro Personal de SUNARP.',
  ],
  'Prescripción adquisitiva de inmuebles': [
    'Se presenta la solicitud con firma de abogado, planos firmados por un profesional y declaraciones de testigos.',
    'La notaría notifica al titular registral y a los colindantes.',
    'Se hacen las publicaciones en los diarios y se colocan carteles en el predio.',
    'El notario inspecciona el inmueble y deja constancia de la posesión.',
    'Si no hay oposición en el plazo de ley, se extiende el instrumento notarial y se inscribe en SUNARP.',
  ],
};

const _pasosPorCategoria = <Categoria, List<String>>{
  Categoria.escrituras: _pasosEscritura,
  Categoria.empresas: [
    'Revisión previa de los documentos (actas, estatuto, vigencias de poder, según el caso).',
    'Elaboración de la minuta o del acta correspondiente, con firma de abogado cuando se requiere.',
    'Firma de la escritura pública por los socios o representantes.',
    'Inscripción en el Registro de Personas Jurídicas de SUNARP.',
  ],
  Categoria.familia: [
    'Revisión previa de sus documentos (puede enviárnoslos por WhatsApp).',
    'Presentación de la solicitud o de los documentos del trámite.',
    'Diligencias que correspondan según el trámite (publicaciones, audiencia o plazos de ley).',
    'Firma y emisión del documento notarial.',
    'Inscripción en SUNARP o comunicación a RENIEC, cuando corresponde.',
  ],
  Categoria.poderes: [
    'Venga con su DNI y los datos de la persona a quien otorga el poder.',
    'La notaría redacta el documento según las facultades que necesite.',
    'Firma ante el notario.',
    'Si corresponde, la notaría lo presenta a SUNARP para su inscripción.',
  ],
  Categoria.certificaciones: [
    'Traiga su DNI y el documento correspondiente.',
    'Se realiza la diligencia ante el notario.',
    'Se le entrega el documento certificado, por lo general en el día.',
  ],
  Categoria.nocontenciosos: [
    'Se presenta la solicitud con firma de abogado y los documentos del caso.',
    'La notaría hace las notificaciones y publicaciones que exige la ley.',
    'Se espera el plazo legal por si hay oposición.',
    'Si no la hay, la notaría extiende el acta o la escritura que corresponde.',
    'Se envían los partes a SUNARP para su inscripción.',
  ],
  Categoria.vehicular: [
    'Revisión previa de la boleta informativa del vehículo y de los documentos.',
    'Las partes vienen con su DNI y firman el acta o la escritura ante el notario.',
    'La notaría envía el parte al Registro de Propiedad Vehicular de SUNARP para su inscripción.',
  ],
};

List<String> pasosDe(Tramite t) => _pasosPorTramite[t.titulo] ?? _pasosPorCategoria[t.cat] ?? _pasosEscritura;
