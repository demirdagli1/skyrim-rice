import QtQuick

Canvas {
    id: c
    property var values: []
    property real maxValue: 100
    onValuesChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const v = values;
        if (!v || v.length < 2) return;
        const step = width / (v.length - 1);
        ctx.beginPath();
        for (let i = 0; i < v.length; i++) {
            const x = i * step;
            const y = height - 1 - Math.min(1, v[i] / maxValue) * (height - 2);
            if (i === 0) ctx.moveTo(x, y); else ctx.lineTo(x, y);
        }
        ctx.strokeStyle = Qt.rgba(0.73, 0.78, 0.84, 0.75);
        ctx.lineWidth = 1;
        ctx.stroke();
        ctx.lineTo(width, height); ctx.lineTo(0, height); ctx.closePath();
        ctx.fillStyle = Qt.rgba(0.73, 0.78, 0.84, 0.10);
        ctx.fill();
    }
}
