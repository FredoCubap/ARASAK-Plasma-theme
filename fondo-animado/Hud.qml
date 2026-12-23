import QtQuick
import org.kde.ksysguard.sensors as Sensors

// Datos reales en el panel inferior izquierdo del fondo y dos arcos junto al anillo.
// Coordenadas de la imagen original (1671x941).
Item {
    id: hud
    width: 1671; height: 941

    readonly property color red: "#ff0a1e"
    readonly property color mid: "#96030D"
    readonly property color pale: "#d5e4e8"
    readonly property int points: 60        // dos minutos de historia

    property var cpuLog: []
    property var netLog: []
    readonly property real cpu: num(cpuS.value)
    readonly property real temp: num(tempS.value)
    readonly property real net: num(downS.value) + num(upS.value)   // bytes por segundo

    function num(v) { const n = Number(v); return isFinite(n) ? n : 0 }
    function pct(s) { return s.value === undefined ? "--" : Math.round(num(s.value)) + "%" }
    function speed(b) {
        if (b < 1e6) return (b / 1e3).toFixed(1) + " kB/s"
        return (b / 1e6).toFixed(1) + " MB/s"
    }

    component S: Sensors.Sensor { updateRateLimit: 2000 }
    S { id: cpuS; sensorId: "cpu/all/usage" }
    S { id: tempS; sensorId: "cpu/all/maximumTemperature" }
    S { id: memS; sensorId: "memory/physical/usedPercent" }
    S { id: swapS; sensorId: "memory/swap/usedPercent" }
    S { id: diskS; sensorId: "disk/all/usedPercent" }
    S { id: downS; sensorId: "network/all/download" }
    S { id: upS; sensorId: "network/all/upload" }

    Timer {
        running: true; repeat: true; interval: 2000; triggeredOnStart: true
        onTriggered: {
            hud.cpuLog = hud.cpuLog.concat([hud.cpu]).slice(-hud.points)
            hud.netLog = hud.netLog.concat([hud.net]).slice(-hud.points)
            cpuGraph.requestPaint(); netGraph.requestPaint(); arcs.requestPaint()
        }
    }

    component Label: Text { color: hud.red; font.family: "monospace"; font.pixelSize: 17; font.bold: true
                            transform: Scale { xScale: 0.82 } }
    component Value: Text { width: 100; horizontalAlignment: Text.AlignRight
                            color: hud.pale; font.family: "monospace"; font.pixelSize: 16
                            transform: Scale { origin.x: 100; xScale: 0.82 } }
    component Bar: Rectangle {
        property real value: 0
        width: 230; height: 12; color: "transparent"; border.color: hud.red; border.width: 1
        Rectangle {
            height: 12; color: hud.red; width: 230 * Math.max(0, Math.min(100, parent.value)) / 100
            Behavior on width { NumberAnimation { duration: 300 } }
        }
    }
    component Graph: Canvas {
        property var log: []
        property real peak: 100
        width: 240; height: 44
        onPaint: {
            const c = getContext("2d"); c.reset()
            const dx = width / (hud.points - 1), x0 = width - (log.length - 1) * dx
            const y = v => height - 2 - Math.min(1, v / peak) * (height - 4)
            c.fillStyle = hud.mid; c.strokeStyle = hud.red; c.lineWidth = 1.2
            if (log.length > 1) {
                c.beginPath(); c.moveTo(x0, height)
                log.forEach((v, i) => c.lineTo(x0 + i * dx, y(v)))
                c.lineTo(width, height); c.fill()
                c.beginPath()
                log.forEach((v, i) => i ? c.lineTo(x0 + i * dx, y(v)) : c.moveTo(x0, y(v)))
                c.stroke()
            }
            c.fillStyle = hud.red; c.fillRect(0, height - 1.5, width, 1.5)
        }
    }

    // tapa el título y los datos dibujados, dejando el marco
    Rectangle { x: 32; y: 564; width: 136; height: 20; color: "#030102" }
    Rectangle { x: 24; y: 590; width: 526; height: 143; color: "#030102" }
    Label { x: 37; y: 563; text: "System Monitor" }

    Label { x: 37; y: 593; text: "CPU" }
    Value { x: 177; y: 594; text: hud.pct(cpuS) }
    Graph { id: cpuGraph; x: 37; y: 614; log: hud.cpuLog }

    Label { x: 37; y: 663; text: "Net" }
    Value { x: 177; y: 664; text: hud.speed(hud.net) }
    // escala propia: el pico reciente llena la gráfica
    Graph { id: netGraph; x: 37; y: 684; log: hud.netLog; peak: Math.max(50e3, ...hud.netLog) }

    Label { x: 307; y: 593; text: "Mem" }
    Value { x: 437; y: 594; text: hud.pct(memS) }
    Bar { x: 307; y: 614; value: hud.num(memS.value) }

    Label { x: 307; y: 643; text: "Swap" }
    Value { x: 437; y: 644; text: hud.pct(swapS) }
    Bar { x: 307; y: 664; value: hud.num(swapS.value) }

    Label { x: 307; y: 693; text: "Disk" }
    Value { x: 437; y: 694; text: hud.pct(diskS) }
    Bar { x: 307; y: 714; value: hud.num(diskS.value) }

    // arcos: CPU a la izquierda, temperatura (30-100 °C) a la derecha
    Canvas {
        id: arcs
        readonly property real c: 300
        readonly property int marks: 30
        x: 835.5 - c; y: 455 - c; width: 2 * c; height: 2 * c
        function gauge(g, from, dir, level, hot) {
            const rad = Math.PI / 180, span = 90
            g.lineWidth = 16; g.strokeStyle = "rgba(3,1,2,0.8)"
            g.beginPath(); g.arc(c, c, 281, (from - 2 * dir) * rad, (from + (span + 2) * dir) * rad, dir < 0); g.stroke()
            g.lineWidth = 9
            for (let i = 0; i < marks; i++) {
                const a = from + dir * (i + 0.2) * span / marks, b = from + dir * (i + 0.75) * span / marks
                const on = (i + 0.5) / marks <= level
                g.strokeStyle = on ? (hot && i >= marks * 0.78 ? "#ffffff" : "#E40314") : "#3a0508"
                g.beginPath(); g.arc(c, c, 281, a * rad, b * rad, dir < 0); g.stroke()
            }
        }
        onPaint: {
            const g = getContext("2d"); g.reset()
            gauge(g, 135, 1, hud.cpu / 100, true)
            gauge(g, 45, -1, (hud.temp - 30) / 70, true)
        }
    }
    component Tag: Rectangle {
        property alias text: tagText.text
        width: tagText.implicitWidth + 14; height: 22; y: 664; color: "#030102"; border.color: hud.mid
        Text { id: tagText; anchors.centerIn: parent; color: hud.red; font.family: "monospace"; font.pixelSize: 14; font.bold: true }
    }
    Tag { x: 632 - width; text: "CPU " + hud.pct(cpuS) }
    Tag { x: 1039; text: "TEMP " + (hud.temp ? Math.round(hud.temp) + "°C" : "--") }
}
