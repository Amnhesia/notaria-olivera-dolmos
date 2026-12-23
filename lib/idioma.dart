/// La página en español: el navegador la anuncia como "es-PE" (así no ofrece traducirla y los
/// lectores de pantalla la pronuncian bien) y los textos propios de Flutter salen en español.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:material_ui/material_ui.dart';

const idioma = Locale('es', 'PE');

const textosEnEspanol = <LocalizationsDelegate<dynamic>>[_Textos(), _TextosCupertino()];

class _Textos extends LocalizationsDelegate<MaterialLocalizations> {
  const _Textos();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'es';
  @override
  Future<MaterialLocalizations> load(Locale locale) => SynchronousFuture(const TextosMaterial());
  @override
  bool shouldReload(_Textos old) => false;
}

class _TextosCupertino extends LocalizationsDelegate<CupertinoLocalizations> {
  const _TextosCupertino();
  @override
  bool isSupported(Locale locale) => locale.languageCode == 'es';
  @override
  Future<CupertinoLocalizations> load(Locale locale) => SynchronousFuture(const _Cupertino());
  @override
  bool shouldReload(_TextosCupertino old) => false;
}

/// Solo los textos que esta página puede llegar a mostrar o leer en voz alta.
class TextosMaterial extends DefaultMaterialLocalizations {
  const TextosMaterial();
  @override
  String get backButtonTooltip => 'Atrás';
  @override
  String get clearButtonTooltip => 'Borrar texto';
  @override
  String get closeButtonTooltip => 'Cerrar';
  @override
  String get closeButtonLabel => 'Cerrar';
  @override
  String get openAppDrawerTooltip => 'Abrir el menú';
  @override
  String get drawerLabel => 'Menú de navegación';
  @override
  String get showMenuTooltip => 'Mostrar el menú';
  @override
  String get popupMenuLabel => 'Menú';
  @override
  String get dialogLabel => 'Ventana';
  @override
  String get alertDialogLabel => 'Aviso';
  @override
  String get bottomSheetLabel => 'Ventana inferior';
  @override
  String get scrimLabel => 'Fondo';
  @override
  String get modalBarrierDismissLabel => 'Cerrar';
  @override
  String get menuDismissLabel => 'Cerrar el menú';
  @override
  String get searchFieldLabel => 'Buscar';
  @override
  String get cancelButtonLabel => 'Cancelar';
  @override
  String get okButtonLabel => 'Aceptar';
  @override
  String get copyButtonLabel => 'Copiar';
  @override
  String get cutButtonLabel => 'Cortar';
  @override
  String get pasteButtonLabel => 'Pegar';
  @override
  String get selectAllButtonLabel => 'Seleccionar todo';
  @override
  String get shareButtonLabel => 'Compartir';
}

class _Cupertino extends DefaultCupertinoLocalizations {
  const _Cupertino();
  @override
  String get copyButtonLabel => 'Copiar';
  @override
  String get cutButtonLabel => 'Cortar';
  @override
  String get pasteButtonLabel => 'Pegar';
  @override
  String get selectAllButtonLabel => 'Seleccionar todo';
  @override
  String get modalBarrierDismissLabel => 'Cerrar';
}
