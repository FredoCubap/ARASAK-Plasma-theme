import QtQuick

Rectangle {
    id: root
    color: "#060404"
    property int stage              // lo actualiza ksplash (1..6)
    property real open: 0.03        // apertura del ojo
    property real shift: 0          // desplazamiento del glitch
    readonly property real u: Math.min(width / 800, height / 800)

    component Layer: Image {
        width: 800; height: 600
        sourceSize: Qt.size(width * root.u, height * root.u)
        smooth: true
    }

    Item {
        id: scene
        width: 800; height: 600
        anchors.centerIn: parent
        scale: root.u

        Item {
            id: eye
            anchors.fill: parent

            Layer { source: "images/hud.svg"; opacity: root.open }
            Layer { source: "images/ghost.svg"; x: -root.shift; opacity: root.shift ? 0.55 : 0
                    transform: Scale { origin.y: 300; yScale: root.open } }

            Item {  // el iris solo se ve por la abertura
                x: 0; width: 800; clip: true
                height: 270 * root.open; y: 300 - height / 2
                Item {
                    width: 800; height: 600; y: -parent.y
                    Layer { source: "images/iris_base.svg" }
                    Layer { source: "images/ring_out.svg"
                        RotationAnimator on rotation { from: 0; to: 360; duration: 5000; loops: Animation.Infinite } }
                    Layer { source: "images/ring_in.svg"
                        RotationAnimator on rotation { from: 360; to: 0; duration: 3200; loops: Animation.Infinite } }
                    Layer { source: "images/core.svg" }
                    Rectangle {  // pupila: cursor de terminal
                        x: 390; y: 275; width: 20; height: 50; color: "#E40314"
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            PauseAnimation { duration: 450 }
                            PropertyAction { value: 0.15 }
                            PauseAnimation { duration: 250 }
                            PropertyAction { value: 1 }
                        }
                    }
                }
            }

            Layer { source: "images/lid_top.svg"; transform: Scale { origin.y: 300; yScale: root.open } }
            Layer { source: "images/lid_bot.svg"; transform: Scale { origin.y: 300; yScale: root.open } }
        }

        Repeater {  // franjas desplazadas
            id: slices
            model: 5
            Rectangle {
                property real sy: 0
                width: 800; height: 10; y: sy; color: root.color
                visible: root.shift !== 0
                ShaderEffectSource {
                    sourceItem: eye
                    sourceRect: Qt.rect(0, parent.sy, 800, parent.height)
                    width: 800; height: parent.height
                    x: root.shift * (index % 2 ? 2.5 : -2)
                }
                Rectangle { width: 800; height: 1.5; color: index % 2 ? "#7D9095" : "#E40314"; opacity: 0.6 }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 610; font.family: "monospace"; font.pixelSize: 18; font.letterSpacing: 4
            color: "#E40314"
            text: ["> INICIANDO ÓPTICA", "> CALIBRANDO IRIS", "> CARGANDO NÚCLEO", "> SINCRONIZANDO", "> ENLACE ESTABLECIDO"][Math.max(0, Math.min(4, root.stage - 1))]
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 648; spacing: 6
            Repeater {
                model: 24
                Rectangle { width: 10; height: 8; color: index < root.stage * 4 ? "#E40314" : "#38474A" }
            }
        }
    }

    Column {  // líneas de barrido
        anchors.fill: parent
        opacity: 0.22
        Repeater { model: Math.ceil(root.height / 4)
            Item { width: root.width; height: 4; Rectangle { width: parent.width; height: 1; color: "#000" } } }
    }

    function glitch(strength) {
        shift = strength
        for (let i = 0; i < slices.count; i++) {
            slices.itemAt(i).sy = 60 + Math.random() * 480
            slices.itemAt(i).height = 4 + Math.random() * 28
        }
        calm.restart()
    }
    Timer { id: calm; interval: 90; onTriggered: root.shift = 0 }
    Timer {
        running: true; repeat: true; interval: 260
        onTriggered: {
            root.glitch((Math.random() < 0.5 ? -1 : 1) * (8 + Math.random() * 22))
            interval = 180 + Math.random() * 600
        }
    }

    // parpadea al arrancar y termina de abrir
    SequentialAnimation {
        running: true
        PauseAnimation { duration: 200 }
        NumberAnimation { target: root; property: "open"; to: 0.35; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "open"; to: 0.06; duration: 120 }
        PauseAnimation { duration: 120 }
        NumberAnimation { target: root; property: "open"; to: 1; duration: 650; easing.type: Easing.OutBack }
    }
}
