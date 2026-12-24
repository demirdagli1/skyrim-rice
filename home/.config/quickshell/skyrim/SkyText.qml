import QtQuick
import QtQuick.Effects

// Text with a soft dark halo so it stays readable on the bright aurora
Text {
    color: Theme.text
    font.family: Theme.bodyFont
    font.pixelSize: 16
    font.weight: Font.DemiBold
    renderType: Text.NativeRendering
    layer.enabled: true
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: "#000000"
        shadowOpacity: 0.85
        shadowBlur: 0.6
        shadowHorizontalOffset: 0
        shadowVerticalOffset: 1
    }
}
