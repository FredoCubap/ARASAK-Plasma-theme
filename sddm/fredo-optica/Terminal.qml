import QtQuick

// Columna de texto que se va escribiendo sola, letra a letra
Text {
    id: term
    property var lines: []
    property int rows: 30
    property var done: []
    property string cur: ""
    property int li: 0

    font.family: "monospace"
    font.pixelSize: 15
    lineHeight: 1.25
    text: done.concat([cur + "█"]).join("\n")

    Timer {
        running: true; repeat: true; interval: 30
        onTriggered: {
            const full = term.lines[term.li % term.lines.length]
            if (term.cur.length < full.length) {
                term.cur = full.substring(0, term.cur.length + 1)
                interval = 15 + Math.random() * 55
            } else {
                term.done = term.done.concat([full]).slice(-(term.rows - 1))
                term.cur = ""
                term.li++
                interval = 120 + Math.random() * 500
            }
        }
    }
}
