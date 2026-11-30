import 'package:material_ui/material_ui.dart';


String statusLabel(int? code) {
  return switch (code) {
    1 => 'Standby',
    2 => 'Ready',
    3 => 'Coming',
    4 => 'Online',
    5 => 'Request',
    6 => 'Offline',
    7 => 'Leaving',
    8 => 'Away',
    9 => 'Pause',
    _ => 'Unknown (${code ?? 'none'})',
  };
}


Color statusColors(int? code) {
  return switch (code) {
    1 => Colors.blue,
    2 => Colors.cyan,
    3 => Colors.teal,
    4 => Colors.green,
    5 => Colors.purpleAccent,
    6 => Colors.red,
    7 => Colors.yellow,
    8 => Colors.teal,
    9 => Colors.orange,
    _ => Colors.grey,
  };
}


int nextStatus(int? code)
{
  return switch(code) {
    1 => 2,
    2 => 3,
    3 => 4,
    4 => 7,
    5 => 4,
    6 => 2,
    7 => 6,
    8 => 4,
    9 => 2,
    _ => 6,
  };
}

// codes salzburg:
// 00 -> auf wache
// 01 -> angenommen
// 02 -> auf anfahrt
// 03 -> am einsatzort
// 04 -> zum zielort
// 05 -> am zielort
// 06 -> einsatz abgeschlossen / einsatzbereich
// 07 -> frei funk

// 08-10 -> position

// 19 -> pause
// 33 -> einsatzort eingetroffen bei pat

// 88 -> ausser betrie
// 80 -> dienstfahrt
