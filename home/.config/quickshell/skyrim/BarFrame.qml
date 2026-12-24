import QtQuick

// Bar background: angled ends, double silver line, dark translucent fill
Canvas {
    id: c
    property real fillOpacity: 0.55
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    function shape(ctx, inset) {
        const h = height, w = width, k = h * 0.32;
        ctx.beginPath();
        ctx.moveTo(inset, h / 2);
        ctx.lineTo(k + inset * 0.6, inset);
        ctx.lineTo(w - k - inset * 0.6, inset);
        ctx.lineTo(w - inset, h / 2);
        ctx.lineTo(w - k - inset * 0.6, h - inset);
        ctx.lineTo(k + inset * 0.6, h - inset);
        ctx.closePath();
    }
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        shape(ctx, 0.5);
        ctx.fillStyle = Qt.rgba(0.043, 0.063, 0.094, fillOpacity);
        ctx.fill();
        ctx.lineWidth = 1;
        ctx.strokeStyle = Qt.rgba(0.62, 0.69, 0.77, 0.75);
        ctx.stroke();
        shape(ctx, 4.5);
        ctx.strokeStyle = Qt.rgba(0.62, 0.69, 0.77, 0.25);
        ctx.stroke();
    }
}
