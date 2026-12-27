import 'package:flutter/foundation.dart';
import 'package:flutter_hbb/common.dart' show SessionID;
import 'package:flutter_hbb/models/model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

class _FFI extends Fake implements FFI {
  @override
  final SessionID sessionId = const Uuid().v4obj();
}

void main() {
  testWidgets('closing the keyboard keeps the zoom chosen while typing',
      (tester) async {
    final canvas = CanvasModel(WeakReference<FFI>(_FFI()));
    canvas.updateSize();
    canvas.update(0, 0, 1);
    canvas.saveMobileOffsetBeforeSoftKeyboard();
    canvas.update(-60, -200, 1.5);
    canvas.restoreMobileOffsetAfterSoftKeyboard();
    await tester.pump(const Duration(milliseconds: 150));
    expect(canvas.scale, 1.5);
    expect(canvas.x, -60);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
