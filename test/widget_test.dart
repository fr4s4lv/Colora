import 'package:flutter_test/flutter_test.dart';

import 'package:colora/engine/spiro.dart';

void main() {
  test('Spirografo: la figura si chiude', () {
    final rig = SpiroRig()
      ..fixedIndex = 0
      ..wheelTeeth = 52;
    final a = rig.penAt(0);
    final b = rig.penAt(rig.closingLength);
    expect((a - b).distance < 0.01, isTrue);
  });
}
