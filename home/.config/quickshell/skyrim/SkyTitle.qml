import QtQuick

// Cinzel heading, always in capitals.
SkyText {
    property string label
    text: label.toUpperCase()
    font.family: Theme.titleFont
}
