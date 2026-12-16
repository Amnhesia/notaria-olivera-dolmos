import 'package:flutter_test/flutter_test.dart';
import 'package:notaria_olivera_dolmos/config.dart';

void main() {
  DateTime t(int mes, int dia, int h, int m) => DateTime.utc(2026, mes, dia, h, m);

  test('formato de 12 horas', () {
    expect(Horario.hora12(9 * 60), '9:00 a. m.');
    expect(Horario.hora12(13 * 60), '1:00 p. m.');
    expect(Horario.hora12(14 * 60 + 30), '2:30 p. m.');
    expect(Horario.hora12(12 * 60), '12 m.');
    expect(Horario.hora12(18 * 60, corto: true), '6 p. m.');
    expect(Horario.laHora(13 * 60), 'la 1:00 p. m.');
    expect(Horario.laHora(18 * 60), 'las 6:00 p. m.');
  });

  test('abierto, refrigerio y cerrado en un día de semana', () {
    final abierto = Horario.estado(t(12, 16, 10, 42)); // miércoles
    expect(abierto.atencion, Atencion.abierto);
    expect(abierto.detalle, 'Atendemos hasta la 1:00 p. m. · cierra en 2 h 18 min');

    final refrigerio = Horario.estado(t(12, 16, 13, 30));
    expect(refrigerio.atencion, Atencion.refrigerio);
    expect(refrigerio.detalle, 'Volvemos a atender a las 2:30 p. m. · en 1 h');

    expect(Horario.estado(t(12, 16, 8, 15)).detalle, 'Hoy abrimos a las 9:00 a. m. · en 45 min');
    expect(Horario.estado(t(12, 16, 18, 0)).detalle, 'Abrimos mañana a las 9:00 a. m.');
  });

  test('fin de semana y feriados', () {
    expect(Horario.estado(t(12, 19, 14, 0)).detalle, 'Abrimos el lunes a las 9:00 a. m.'); // sábado tarde
    final navidad = Horario.estado(t(12, 25, 10, 0)); // viernes feriado
    expect(navidad.atencion, Atencion.feriado);
    expect(navidad.detalle, 'Abrimos mañana a las 9:00 a. m.');
    expect(Horario.estado(t(12, 24, 18, 30)).detalle, 'Abrimos el sábado a las 9:00 a. m.');
    // Semana Santa 2026: Pascua el 5 de abril.
    expect(Horario.esFeriado(t(4, 2, 0, 0)), isTrue);
    expect(Horario.esFeriado(t(4, 3, 0, 0)), isTrue);
    expect(Horario.esFeriado(t(4, 6, 0, 0)), isFalse);
    expect(Horario.estado(t(4, 1, 19, 0)).detalle, 'Abrimos el sábado a las 9:00 a. m.');
  });

  test('resumen del día y estado breve', () {
    String plano(String s) => s.replaceAll('\u00A0', ' ').replaceAll('\u2060', '');
    expect(plano(Horario.resumen(t(12, 16, 10, 0))), '9 a. m.–1 p. m. y 2:30–6 p. m.');
    expect(plano(Horario.resumen(t(12, 19, 10, 0))), '9 a. m.–1 p. m.');
    expect(Horario.resumen(t(12, 20, 10, 0)), 'cerrado');
    expect(Horario.estado(t(12, 16, 10, 42)).breve, 'cierra a la 1:00 p. m.');
    expect(Horario.estado(t(12, 19, 14, 0)).breve, 'abre el lunes a las 9:00 a. m.');
  });

  test('horas sin cortes de línea', () {
    expect(Horario.sinCortes('Abrimos a las 2:30 p. m. · en 1 h'), 'Abrimos a las 2:30\u00A0p.\u00A0m. · en 1 h');
    expect(Horario.sinCortes('a las 12 m.'), 'a las 12\u00A0m.');
  });
}
