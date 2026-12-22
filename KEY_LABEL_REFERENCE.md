# Key Label Reference

This document shows the mapping between `UniversalKey` enum values and their expected `keyLabel` values as returned by Flutter's `LogicalKeyboardKey`.

## Letters (Lowercase Keys)

| UniversalKey | Expected Label |
|--------------|----------------|
| `a` | Key A |
| `b` | Key B |
| `c` | Key C |
| `d` | Key D |
| `e` | Key E |
| `f` | Key F |
| `g` | Key G |
| `h` | Key H |
| `i` | Key I |
| `j` | Key J |
| `k` | Key K |
| `l` | Key L |
| `m` | Key M |
| `n` | Key N |
| `o` | Key O |
| `p` | Key P |
| `q` | Key Q |
| `r` | Key R |
| `s` | Key S |
| `t` | Key T |
| `u` | Key U |
| `v` | Key V |
| `w` | Key W |
| `x` | Key X |
| `y` | Key Y |
| `z` | Key Z |

## Numbers

| UniversalKey | Expected Label |
|--------------|----------------|
| `num0` | Digit 0 |
| `num1` | Digit 1 |
| `num2` | Digit 2 |
| `num3` | Digit 3 |
| `num4` | Digit 4 |
| `num5` | Digit 5 |
| `num6` | Digit 6 |
| `num7` | Digit 7 |
| `num8` | Digit 8 |
| `num9` | Digit 9 |

## Symbols

| UniversalKey | Expected Label |
|--------------|----------------|
| `space` | Space |
| `quote` | Quote Single |
| `comma` | Comma |
| `minus` | Minus |
| `period` | Period |
| `slash` | Slash |
| `semicolon` | Semicolon |
| `equal` | Equal |
| `leftBracket` | Bracket Left |
| `backslash` | Backslash |
| `rightBracket` | Bracket Right |
| `grave` | Backquote |

## Special Keys

| UniversalKey | Expected Label |
|--------------|----------------|
| `returnKey` | Enter |
| `tab` | Tab |
| `delete` | Backspace |
| `escape` | Escape |
| `forwardDelete` | Delete |

## Modifiers

| UniversalKey | Expected Label |
|--------------|----------------|
| `leftControl` | Control Left |
| `rightControl` | Control Right |
| `leftShift` | Shift Left |
| `rightShift` | Shift Right |
| `leftAlt` | Alt Left |
| `rightAlt` | Alt Right |
| `leftCommand` | Meta Left |
| `rightCommand` | Meta Right |
| `capsLock` | Caps Lock |
| `function` | Fn |

## Function Keys

| UniversalKey | Expected Label |
|--------------|----------------|
| `f1` | F1 |
| `f2` | F2 |
| `f3` | F3 |
| `f4` | F4 |
| `f5` | F5 |
| `f6` | F6 |
| `f7` | F7 |
| `f8` | F8 |
| `f9` | F9 |
| `f10` | F10 |
| `f11` | F11 |
| `f12` | F12 |
| `f13` | F13 |
| `f14` | F14 |
| `f15` | F15 |
| `f16` | F16 |
| `f17` | F17 |
| `f18` | F18 |
| `f19` | F19 |
| `f20` | F20 |

## Arrow Keys

| UniversalKey | Expected Label |
|--------------|----------------|
| `arrowDown` | Arrow Down |
| `arrowLeft` | Arrow Left |
| `arrowRight` | Arrow Right |
| `arrowUp` | Arrow Up |

## Navigation

| UniversalKey | Expected Label |
|--------------|----------------|
| `end` | End |
| `home` | Home |
| `pageDown` | Page Down |
| `pageUp` | Page Up |
| `help` | Help |

## Numpad

| UniversalKey | Expected Label |
|--------------|----------------|
| `numPadEnter` | Numpad Enter |
| `numPadMultiply` | Numpad Multiply |
| `numPadAdd` | Numpad Add |
| `numPadSubtract` | Numpad Subtract |
| `numPadDecimal` | Numpad Decimal |
| `numPadDivide` | Numpad Divide |
| `numPad0` | Numpad 0 |
| `numPad1` | Numpad 1 |
| `numPad2` | Numpad 2 |
| `numPad3` | Numpad 3 |
| `numPad4` | Numpad 4 |
| `numPad5` | Numpad 5 |
| `numPad6` | Numpad 6 |
| `numPad7` | Numpad 7 |
| `numPad8` | Numpad 8 |
| `numPad9` | Numpad 9 |

## Media Keys

| UniversalKey | Expected Label |
|--------------|----------------|
| `volumeDown` | Audio Volume Down |
| `volumeUp` | Audio Volume Up |
| `mute` | Audio Volume Mute |

## Notes

1. **Case Sensitivity**: Labels are case-sensitive. "Key A" ≠ "key a"
2. **No Uppercase**: UniversalKey enum only has lowercase letters (a-z), not uppercase (A-Z)
3. **Platform Differences**: Some keys may not be available on all platforms
4. **Keyboard Hardware**: Media keys and F13-F20 require specific keyboard support

