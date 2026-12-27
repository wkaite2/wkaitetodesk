import 'dart:math';

import 'package:flutter/widgets.dart';

// updatePan divides by the canvas scale. Limit a finger movement to two
// remote pixels per logical pixel even when fitting a large desktop to a phone.
Offset androidTrackpadDelta(Offset delta, double scale) =>
    delta * min(1.0, 2 * scale);

({String committed, int backspaces, String insert}) androidKeyboardEdit(
    String previous, TextEditingValue value) {
  final composing = value.isComposingRangeValid && !value.composing.isCollapsed;
  // Punctuation after an unfinished pinyin syllable must wait for the word.
  final committed =
      composing ? value.text.substring(0, value.composing.start) : value.text;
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
  return (
    committed: committed,
    // Clearing the IME buffer must not erase the entire session's input.
    backspaces:
        committed.isEmpty ? 1 : previous.substring(prefix).characters.length,
    insert: committed.substring(prefix)
  );
}
