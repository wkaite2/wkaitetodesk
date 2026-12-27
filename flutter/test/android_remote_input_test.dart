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

  test('pinyin, partial commits and cancellation only send selected text', () {
    var committed = '';
    final sent = <String>[];
    void update(String text, [String composing = '']) {
      final value = TextEditingValue(
        text: text + composing,
        composing:
            TextRange(start: text.length, end: text.length + composing.length),
      );
      final edit = androidKeyboardEdit(committed, value);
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
    final edit =
        androidKeyboardEdit('你好世介', const TextEditingValue(text: '你好世界'));
    expect(edit.backspaces, 1);
    expect(edit.insert, '界');
  });

  test('a comma after composing pinyin is sent once, after its word', () {
    for (final comma in [',', '，']) {
      final pending = androidKeyboardEdit(
          '好',
          TextEditingValue(
              text: '好ni$comma', composing: const TextRange(start: 1, end: 3)));
      expect(pending.insert, isEmpty);
      final done = androidKeyboardEdit(
          pending.committed, TextEditingValue(text: '好你$comma'));
      expect(done.backspaces, 0);
      expect(done.insert, '你$comma');
    }
  });

  test('real ones are editable text and clearing the IME does not replay them',
      () {
    const digits = TextEditingValue(text: '1111');
    expect(androidKeyboardEdit('', digits).insert, digits.text);
    final correction =
        androidKeyboardEdit(digits.text, const TextEditingValue(text: '112'));
    expect(correction.backspaces, 2);
    expect(correction.insert, '2');
    final reset = androidKeyboardEdit(digits.text, TextEditingValue.empty);
    expect(reset.insert, isEmpty);
    expect(reset.backspaces, 1);
  });
}
