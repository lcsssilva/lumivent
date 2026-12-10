import 'package:flutter_test/flutter_test.dart';
import 'package:lumivent/features/monitoring/monitoring.dart';

void main() {
  test('the verified board gets the reference IDs and names', () {
    final layout = BoardSensorLayout.forBoard(
      vendor: ' Gigabyte Technology Co., Ltd. ',
      name: 'B650E AORUS MASTER\n',
    );
    expect(layout, same(BoardSensorLayout.reference));
    expect(layout.fans.first.id, 'board.fan.cpu');
    expect(layout.temps[2].id, Metrics.boardCpuSocket);
  });

  test('other or unknown boards get the neutral layout', () {
    for (final (vendor, name) in [
      ('ASUSTeK COMPUTER INC.', 'ROG STRIX B650E-F'),
      ('Gigabyte Technology Co., Ltd.', 'B650 AORUS ELITE'),
      (null, 'B650E AORUS MASTER'),
      ('Gigabyte Technology Co., Ltd.', null),
      (null, null),
    ]) {
      expect(
        BoardSensorLayout.forBoard(vendor: vendor, name: name),
        same(BoardSensorLayout.generic),
        reason: '$vendor / $name',
      );
    }
  });

  test('the neutral layout has one ordered entry per chip position', () {
    final g = BoardSensorLayout.generic;
    expect(g.temps.length, 9); // IT8689E 6 + IT8792E 3
    expect(g.fans.length, 8); // IT8689E 5 + IT8792E 3
    expect(g.temps.first.id, 'board.temp1');
    expect(g.temps.last.id, 'board.temp9');
    expect(g.fans.first.id, 'board.fan1');
    expect(g.fans.last.id, 'board.fan8');
    expect(g.temps.first.label, 'Temperature 1');
    expect(g.fans.first.label, 'Fan 1');
  });

  test('reference and neutral IDs never collide', () {
    final ids = [
      for (final d in BoardSensorLayout.knownTemps) d.id,
      for (final d in BoardSensorLayout.knownFans) d.id,
    ];
    expect(ids.toSet().length, ids.length);
    expect(
      BoardSensorLayout.reference.temps.length,
      BoardSensorLayout.generic.temps.length,
    );
    expect(
      BoardSensorLayout.reference.fans.length,
      BoardSensorLayout.generic.fans.length,
    );
  });
}
