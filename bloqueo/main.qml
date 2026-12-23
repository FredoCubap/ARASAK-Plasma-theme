import QtQuick
import org.kde.plasma.plasmoid

// Fondo para la pantalla de bloqueo. Solo dibuja: no recibe teclado ni ratón, y la
// contraseña la gestiona por entero la pantalla original de KDE.
WallpaperItem {
    id: root

    readonly property color red: "#E40314"
    readonly property color dark: "#5F0308"
    readonly property color light: "#7D9095"

    // "authenticator" solo existe dentro de la pantalla de bloqueo
    readonly property var auth: typeof authenticator !== "undefined" ? authenticator : null
    readonly property var win: root.Window.window
    readonly property var field: auth && win ? win.activeFocusItem : null
    // solo la cantidad de letras, para dilatar la pupila
    readonly property int typed: field && typeof field.text === "string" && field.echoMode !== undefined ? field.text.length : 0

    property real open: 0.03
    property real shift: 0
    property real t: 0   // segundos
    property bool denied: false
    readonly property real k: 0.7   // tamaño del ojo

    Rectangle { anchors.fill: parent; color: "#060404" }

    Terminal {
        x: 30; y: 30; color: root.red; opacity: 0.6; rows: 26
        lines: ["$ optica --centinela", "[ OK ] sesión sellada", "[ OK ] memoria cifrada", "$ scan --perimetro",
                "  sector 01 ........ limpio", "  sector 02 ........ limpio", "  sector 03 ........ limpio",
                "$ netwatch --status", "  cortafuegos: ACTIVO", "  intrusos: 0", "$ who --presencia",
                "  operador ausente", "[WARN] nadie frente al terminal", "$ tail -f /var/log/optica",
                "  0x7F3A  vigilando", "  0x91C0  vigilando", "  0x0E11  latido", ""]
    }
    Terminal {
        x: root.width - 420; y: 30; color: root.light; opacity: 0.55; rows: 26
        lines: ["> MODO CENTINELA", "> enlace neuronal: en pausa", "0100 1111 0111 0000", "1010 0011 1100 0101",
                "> rastreando presencia...", "  lat ██.████  lon ██.████", "> ICE nivel 4 desplegado", "while locked:",
                "    watch(everything)", "> buffer de visión: 98%", "DE AD BE EF 00 13 37", "> nada que reportar",
                "> ojo en guardia", ""]
    }

    Item {
        id: overlay
        anchors.fill: parent

        Item {
            id: stageBox
            width: 1920; height: 1080
            anchors.centerIn: parent
            scale: Math.min(overlay.width / 1920, overlay.height / 1080)

            Item {
                id: eye
                width: 800; height: 600
                x: 560; y: -108
                scale: root.k
                component Layer: Image { width: 800; height: 600; sourceSize: Qt.size(1600, 1200); smooth: true; mipmap: true }

                Layer { source: "images/hud.svg"; opacity: root.open }
                Layer { source: "images/ghost.svg"; x: -root.shift; opacity: root.shift ? 0.55 : 0
                        transform: Scale { origin.y: 300; yScale: root.open } }
                Item {
                    width: 800; clip: true
                    height: 270 * root.open; y: 300 - height / 2
                    Item {
                        width: 800; height: 600; y: -parent.y
                        Layer { source: "images/iris_base.svg" }
                        Layer { source: "images/ring_out.svg"; rotation: root.t * (root.denied ? 400 : 40) }
                        Layer { source: "images/ring_in.svg"; rotation: -root.t * 60 }
                        Layer { source: "images/core.svg" }
                        Rectangle {
                            width: 20 + Math.min(root.typed, 12) * 1.5; height: 50
                            x: 400 - width / 2; y: 275; color: root.denied ? "#ffffff" : root.red
                            Behavior on width { NumberAnimation { duration: 90 } }
                            opacity: (root.t % 0.95) < 0.6 ? 1 : 0.15
                        }
                    }
                }
                Layer { source: "images/lid_top.svg"; transform: Scale { origin.y: 300; yScale: root.open } }
                Layer { source: "images/lid_bot.svg"; transform: Scale { origin.y: 300; yScale: root.open } }
            }

            Repeater {
                id: slices
                model: 6
                Rectangle {
                    property real sy: 0
                    // el ojo está escalado: las franjas siguen su tamaño real en pantalla
                    x: 960 - width / 2; y: eye.y + 300 + (sy - 300) * root.k; width: 800 * root.k; height: 8; color: "#060404"
                    visible: root.shift !== 0
                    ShaderEffectSource {
                        sourceItem: eye
                        sourceRect: Qt.rect(0, parent.sy, 800, parent.height / root.k)
                        width: parent.width; height: parent.height
                        x: root.shift * (index % 2 ? 2.2 : -1.8)
                    }
                    Rectangle { width: parent.width; height: 1.5; color: index % 2 ? root.light : root.red; opacity: 0.6 }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 880
                visible: root.denied
                font.family: "monospace"; font.pixelSize: 34; font.letterSpacing: 8
                text: "!! ACCESO DENEGADO !!"; color: "#ffffff"
            }
            Text {
                id: clock
                anchors.horizontalCenter: parent.horizontalCenter; y: 960
                font.family: "monospace"; font.pixelSize: 44; color: root.red
                function tick() {
                    const now = new Date()
                    text = Qt.formatDateTime(now, "HH:mm")
                    date.text = Qt.formatDateTime(now, "dd.MM.yyyy")
                }
                Component.onCompleted: tick()
                Timer { running: true; repeat: true; interval: 1000; onTriggered: clock.tick() }
            }
            Text {
                id: date
                anchors.horizontalCenter: parent.horizontalCenter; y: 1016
                font.family: "monospace"; font.pixelSize: 20; color: root.light
            }
        }
    }

    // Al pedir la contraseña, KDE difumina y aclara el fondo, y el negro queda gris.
    // Se oculta solo esa capa. Si KDE la cambia y no aparece, todo sigue funcionando
    // y simplemente se verá difuminado.
    function hideFader(item, depth) {
        if (!item || depth > 12) return false
        if (item.factor !== undefined && item.mainStack !== undefined && item.footer !== undefined) {
            item.visible = false
            return true
        }
        for (let i = 0; i < item.children.length; i++)
            if (hideFader(item.children[i], depth + 1)) return true
        return false
    }
    Timer {
        property int tries: 0
        running: root.auth !== null && tries < 20; repeat: true; interval: 100
        onTriggered: tries = root.win && root.hideFader(root.win.contentItem, 0) ? 20 : tries + 1
    }

    function glitch(strength) {
        shift = strength
        for (let i = 0; i < slices.count; i++) {
            slices.itemAt(i).sy = 60 + Math.random() * 480
            slices.itemAt(i).height = 4 + Math.random() * 22
        }
        calm.restart()
    }

    Connections {
        target: root.auth
        ignoreUnknownSignals: true
        function onFailed(kind) {
            if (kind) return   // huella o tarjeta, no la contraseña
            root.denied = true
            rage.restart(); reset.restart()
        }
    }

    // 30 fotogramas por segundo, como el anillo del escritorio
    Timer { running: true; repeat: true; interval: 33; onTriggered: root.t = (root.t + 0.033) % 342 }
    Timer { id: calm; interval: 90; onTriggered: root.shift = 0 }
    Timer { id: reset; interval: 2500; onTriggered: root.denied = false }
    Timer {
        running: true; repeat: true; interval: 900
        onTriggered: {
            root.glitch((Math.random() < 0.5 ? -1 : 1) * (6 + Math.random() * 18))
            interval = root.denied ? 120 : 1500 + Math.random() * 4000
        }
    }
    SequentialAnimation {
        id: rage
        ScriptAction { script: root.glitch(45) }
        NumberAnimation { target: root; property: "open"; to: 0.3; duration: 140 }
        ScriptAction { script: root.glitch(-38) }
        PauseAnimation { duration: 700 }
        NumberAnimation { target: root; property: "open"; to: 1; duration: 450; easing.type: Easing.OutBack }
    }
    SequentialAnimation {
        running: true
        PauseAnimation { duration: 300 }
        NumberAnimation { target: root; property: "open"; to: 0.35; duration: 220; easing.type: Easing.OutQuad }
        NumberAnimation { target: root; property: "open"; to: 0.06; duration: 120 }
        PauseAnimation { duration: 120 }
        NumberAnimation { target: root; property: "open"; to: 1; duration: 650; easing.type: Easing.OutBack }
    }
}
