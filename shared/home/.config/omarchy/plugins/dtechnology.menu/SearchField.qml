import QtQuick

// The menu's search line as a normal text box: a visible caret, Left/Right and
// Home/End to move it, Shift or the mouse to select, and Ctrl+A/C/X/V/Z. Based
// on Omarchy's append-only FilterInput (qs.Ui), which hides the caret and
// clears every selection.
TextInput {
  id: root

  // Sees every key first; whatever it leaves unaccepted is edited here.
  property Item keyHandler: null

  focus: true
  clip: true
  selectByMouse: true
  Keys.priority: Keys.BeforeItem
  Keys.forwardTo: keyHandler ? [keyHandler] : []
  // Alt and Super chords are shortcuts, never text.
  Keys.onPressed: function(event) {
    if (event.modifiers & (Qt.AltModifier | Qt.MetaModifier)) event.accepted = true
  }

  // Caret and selection, nothing left for the menu: Right may open a row and
  // Delete may uninstall an app only from here.
  readonly property bool atEnd: cursorPosition === length && selectionStart === selectionEnd

  HoverHandler { cursorShape: Qt.IBeamCursor }
}
