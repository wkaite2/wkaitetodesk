import 'package:flutter/widgets.dart';
import 'package:flutter_hbb/mobile/android_remote_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a short trackpad drag stays precise on a scaled-down desktop', () {
    const delta = Offset(10, -5);
    const scale = 360 / 1920;
    expect(androidTrackpadDelta(delta, scale) / scale, const Offset(20, -10));
    expect(androidTrackpadDelta(delta, 1), delta);
  });

  const pad = '1111';
  test('pinyin, partial commits and cancellation only send selected text', () {
    var committed = pad;
    final sent = <String>[];
    void update(String text, [String composing = '']) {
      final value = TextEditingValue(
        text: pad + text + composing,
        composing: TextRange(
            start: pad.length + text.length,
            end: pad.length + text.length + composing.length),
      );
      final edit = androidKeyboardEdit(committed, value, pad);
      committed = edit.committed;
      expect(edit.backspaces, 0);
      if (edit.insert.isNotEmpty) sent.add(edit.insert);
    }

    update('', 'n');
    update('', 'ni');
    update('你', 'hao');
    update('你好');
    update('你好', '测试');
    update('你好测试');
    update('你好测试', 'quxiao');
    update('你好测试');
    expect(sent, ['你', '好', '测试']);
  });

  test('a corrected candidate replaces only the previous committed suffix', () {
    final edit = androidKeyboardEdit(
        '$pad你好世介', const TextEditingValue(text: '$pad你好世界'), pad);
    expect(edit.backspaces, 1);
    expect(edit.insert, '界');
    expect(androidKeyboardEdit(pad, TextEditingValue.empty, pad).backspaces, 1);
  });
}
