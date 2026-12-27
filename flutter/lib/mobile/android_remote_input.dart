import 'dart:math';

import 'package:flutter/widgets.dart';

// updatePan divides by the canvas scale. Limit a finger movement to two
// remote pixels per logical pixel even when fitting a large desktop to a phone.
Offset androidTrackpadDelta(Offset delta, double scale) =>
    delta * min(1.0, 2 * scale);

({String committed, int backspaces, String insert}) androidKeyboardEdit(
    String previous, TextEditingValue value, String padding) {
  final composing = value.isComposingRangeValid && !value.composing.isCollapsed;
  final committed = composing
      ? value.text.replaceRange(value.composing.start, value.composing.end, '')
      : value.text;
  if (committed.startsWith(previous)) {
    return (
      committed: committed,
      backspaces: 0,
      insert: committed.substring(previous.length)
    );
  }
  // A keyboard can mark already committed text for conversion again.
  if (composing) {
    return (committed: previous, backspaces: 0, insert: '');
  }

  final oldChars = previous.characters.iterator;
  final newChars = committed.characters.iterator;
  var prefix = 0;
  while (oldChars.moveNext() &&
      newChars.moveNext() &&
      oldChars.current == newChars.current) {
    prefix += oldChars.current.length;
  }
  final insert = committed.substring(prefix);
  // The leading ones are local padding for Backspace. An IME resetting its
  // buffer must never erase that many characters on the remote computer.
  final inPadding = padding.startsWith(previous.substring(0, prefix + 1));
  return (
    committed: committed,
    backspaces: inPadding
        ? (insert.isEmpty ? 1 : 0)
        : previous.substring(prefix).characters.length,
    insert: insert
  );
}
