/// Búsqueda por situación: para quien no sabe cómo se llama el trámite que necesita.
library;

import 'package:material_ui/material_ui.dart' show IconData, Icons;

import 'models.dart';
import 'tramites.dart';

class Situacion {
  const Situacion(this.texto, this.icono, this.titulos);

  /// La situación, como la diría la persona.
  final String texto;
  final IconData icono;

  /// Títulos de los trámites que le sirven, del más común al menos común.
  final List<String> titulos;

  /// Los trámites de esta situación, en el orden indicado.
  List<Tramite> get opciones => [
    for (final titulo in titulos)
      for (final t in tramites)
        if (t.titulo == titulo) t,
  ];
}

const situaciones = <Situacion>[
  Situacion('Voy a comprar o vender una casa o un terreno', Icons.home_work_outlined, [
    'Compraventa de inmueble',
    'Contrato preparatorio y arras',
    'Transferencia de posesión de predios',
  ]),
  Situacion('Quiero dejar mis bienes a mis hijos o familiares', Icons.volunteer_activism_outlined, [
    'Anticipo de legítima',
    'Donación de bien inmueble',
    'Testamento',
  ]),
  Situacion('Falleció un familiar y dejó bienes', Icons.family_restroom_outlined, [
    'Sucesión intestada',
    'División y partición',
    'Inventario de bienes',
  ]),
  Situacion('Mi hijo o hija menor de edad va a viajar', Icons.flight_takeoff_outlined, [
    'Viaje de menor al interior del país',
    'Viaje de menor al exterior',
  ]),
  Situacion('Necesito que otra persona haga un trámite por mí', Icons.handshake_outlined, [
    'Carta poder con firma legalizada',
    'Poder fuera de registro',
    'Poder por escritura pública',
  ]),
  Situacion('Voy a formar un negocio o una asociación', Icons.storefront_outlined, [
    'Constitución de E.I.R.L.',
    'Constitución de sociedades',
    'Constitución de empresa vía SID',
    'Constitución de asociación',
  ]),
  Situacion('Compré o vendí un carro o una moto', Icons.directions_car_outlined, ['Transferencia vehicular']),
  Situacion('Me voy a casar, convivo o me voy a separar', Icons.favorite_border_rounded, [
    'Matrimonio civil notarial',
    'Reconocimiento de unión de hecho',
    'Separación convencional y divorcio',
    'Separación de patrimonios',
  ]),
  Situacion('Necesito legalizar una firma o una copia', Icons.approval_outlined, [
    'Certificación de firmas',
    'Certificación de copias',
    'Carta poder con firma legalizada',
  ]),
  Situacion('Quiero enviar una carta notarial', Icons.mark_email_read_outlined, ['Carta notarial']),
  Situacion('Mi terreno o mi casa no tiene los papeles en regla', Icons.rule_folder_outlined, [
    'Prescripción adquisitiva de inmuebles',
    'Rectificación de áreas y linderos',
    'Transferencia de posesión de predios',
  ]),
  Situacion('Voy a alquilar, o mi inquilino no se va', Icons.key_outlined, ['Arrendamiento por escritura pública', 'Desalojo notarial']),
  Situacion('Tengo una hipoteca o voy a dar un bien en garantía', Icons.account_balance_outlined, [
    'Constitución de hipoteca',
    'Levantamiento de hipoteca',
    'Garantía mobiliaria vehicular',
  ]),
  Situacion('Hay un error en una partida de nacimiento, matrimonio o defunción', Icons.edit_note_rounded, ['Rectificación de partidas']),
];
