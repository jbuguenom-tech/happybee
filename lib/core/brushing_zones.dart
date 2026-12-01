/// Zonas de cepillado guiadas (RF-07). 6 zonas × (duración / 6) segundos.
class BrushingZone {
  const BrushingZone({
    required this.title,
    required this.instruction,
    required this.cheer,
  });

  final String title;
  final String instruction;
  final String cheer;
}

const List<BrushingZone> brushingZones = [
  BrushingZone(
    title: 'Arriba · por fuera',
    instruction:
        'Barre suave desde la encía hacia el diente, de lado a lado, por la cara de afuera.',
    cheer: '¡Zzz-uper! Vamos con los dientes de arriba',
  ),
  BrushingZone(
    title: 'Arriba · por dentro',
    instruction:
        'Ahora la cara de adentro de los dientes de arriba: barre de la encía hacia el borde.',
    cheer: '¡Sigue así, campeón/a!',
  ),
  BrushingZone(
    title: 'Abajo · por fuera',
    instruction:
        'Dientes de abajo, cara de afuera. Barre de la encía hacia el diente.',
    cheer: '¡Ya vas a la mitad!',
  ),
  BrushingZone(
    title: 'Abajo · por dentro',
    instruction:
        'Cara de adentro de los dientes de abajo. Movimientos cortos y suaves.',
    cheer: '¡Casi lo logras!',
  ),
  BrushingZone(
    title: 'Muelas · masticar',
    instruction:
        'Cepilla la parte plana de las muelas, de atrás hacia adelante, como si masticaras.',
    cheer: '¡Muelas brillantes!',
  ),
  BrushingZone(
    title: 'Lengua',
    instruction:
        'Cepilla tu lengua con cuidado, de atrás hacia adelante. ¡Último tramo!',
    cheer: '¡Último esfuerzo, abeja feliz!',
  ),
];

/// Zona activa según el tiempo transcurrido. Pura y testeable.
int zoneIndexFor(int elapsedSeconds, int totalSeconds, {int zones = 6}) {
  if (totalSeconds <= 0 || zones <= 0) return 0;
  final idx = (elapsedSeconds * zones) ~/ totalSeconds;
  return idx.clamp(0, zones - 1).toInt();
}
