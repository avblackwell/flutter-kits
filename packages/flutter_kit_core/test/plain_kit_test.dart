import 'package:flutter_kit_core/flutter_kit_core.dart';

import 'kit_conformance.dart';

void main() {
  expectSkinCoversEveryPart('Plain', PlainKit.light());
  expectSkinCoversEveryPart('Plain dark', PlainKit.dark());
}
