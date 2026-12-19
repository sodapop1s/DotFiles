import QtQuick

// One glyph from the Nerd Font's Material Design set, by code point (0xF0928, ...).
Text {
    property int code: 0
    property int size: 18
    text: code ? String.fromCodePoint(code) : ""
    color: Theme.text
    font { family: Theme.fontMono; pixelSize: size }
}
