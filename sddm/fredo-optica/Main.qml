import QtQuick
import QtQml.Models

Rectangle {
    id: root
    width: 1920; height: 1080
    color: "#060404"

    readonly property color red: "#E40314"
    readonly property color mid: "#96030D"
    readonly property color dark: "#5F0308"
    readonly property color steel: "#38474A"
    readonly property color light: "#7D9095"

    property real open: 0.03
    property real shift: 0
    property bool denied: false
    property bool busy: false
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property var users: []
    property var sessions: []

    Instantiator {
        model: userModel
        delegate: QtObject { required property string name; required property int index
            Component.onCompleted: { const a = root.users.slice(); a[index] = name; root.users = a } }
    }
    Instantiator {
        model: sessionModel
        delegate: QtObject { required property string name; required property int index
            Component.onCompleted: { const a = root.sessions.slice(); a[index] = name; root.sessions = a } }
    }

    // ---------- terminales de fondo ----------
    Terminal {
        x: 30; y: 30; color: root.red; opacity: 0.7; rows: 26
        lines: ["$ optica --boot", "[ OK ] núcleo óptico en línea", "[ OK ] calibrando iris .......... 100%",
                "$ scan --perimetro", "  sector 01 ........ limpio", "  sector 02 ........ limpio", "  sector 03 ........ limpio",
                "$ netwatch --status", "  cortafuegos: ACTIVO", "  intrusos: 0", "$ sync --memoria", "  bloques verificados: 4096",
                "[WARN] anomalía térmica descartada", "$ whoami", "  esperando identificación...", "$ tail -f /var/log/optica",
                "  0x7F3A  handshake", "  0x91C0  cifrado ok", "  0x0E11  latido", ""]
    }
    Terminal {
        x: root.width - 420; y: 30; color: root.light; opacity: 0.65; rows: 26
        lines: ["> PROTOCOLO SKYNET v13.0", "> enlace neuronal: estable", "0100 1111 0111 0000", "1010 0011 1100 0101",
                "> rastreando señal...", "  lat ██.████  lon ██.████", "> ICE nivel 4 desplegado", "for target in perimeter:",
                "    watch(target)", "> buffer de visión: 98%", "> kernel: debian trixie", "> reloj sincronizado",
                "DE AD BE EF 00 13 37", "> nada que reportar", "> ojo en guardia", ""]
    }

    Item {
        id: stageBox
        width: 1920; height: 1080
        anchors.centerIn: parent
        scale: Math.min(root.width / 1920, root.height / 1080)

        // ---------- ojo ----------
        Item {
            id: eye
            width: 800; height: 600
            x: 560; y: -10
            scale: 0.95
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
                    Layer { source: "images/ring_out.svg"
                        RotationAnimator on rotation { from: 0; to: 360; duration: root.busy ? 900 : 9000; loops: Animation.Infinite } }
                    Layer { source: "images/ring_in.svg"
                        RotationAnimator on rotation { from: 360; to: 0; duration: 6000; loops: Animation.Infinite } }
                    Layer { source: "images/core.svg" }
                    Rectangle {
                        // la pupila se ensancha mientras se escribe la contraseña
                        width: 20 + Math.min(pass.text.length, 12) * 1.5; height: 50
                        x: 400 - width / 2; y: 275; color: root.red
                        Behavior on width { NumberAnimation { duration: 90 } }
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            PauseAnimation { duration: 600 }
                            PropertyAction { value: 0.15 }
                            PauseAnimation { duration: 350 }
                            PropertyAction { value: 1 }
                        }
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
                x: eye.x; y: eye.y + sy; width: 800; height: 10; color: root.color
                visible: root.shift !== 0
                ShaderEffectSource {
                    sourceItem: eye
                    sourceRect: Qt.rect(0, parent.sy, 800, parent.height)
                    width: 800; height: parent.height
                    x: root.shift * (index % 2 ? 2.2 : -1.8)
                }
                Rectangle { width: 800; height: 1.5; color: index % 2 ? root.light : root.red; opacity: 0.6 }
            }
        }

        // ---------- acceso ----------
        component Txt: Text { font.family: "monospace"; color: root.red; font.pixelSize: 18 }
        component Btn: Txt {
            signal clicked
            activeFocusOnTab: true
            color: area.containsMouse || activeFocus ? "#ffffff" : root.red
            Keys.onReturnPressed: clicked()
            Keys.onSpacePressed: clicked()
            MouseArea { id: area; anchors.fill: parent; anchors.margins: -8; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
        }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 610; spacing: 18

            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                font.pixelSize: 24; font.letterSpacing: 6
                text: root.denied ? "!! ACCESO DENEGADO !!" : root.busy ? "> VERIFICANDO IDENTIDAD" : "> IDENTIFÍCATE"
                color: root.denied ? "#ffffff" : root.red
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 18
                Btn { text: "<"; onClicked: root.userIndex = (root.userIndex + root.users.length - 1) % root.users.length }
                Txt { width: 300; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 22; text: root.users[root.userIndex] || "" }
                Btn { text: ">"; onClicked: root.userIndex = (root.userIndex + 1) % root.users.length }
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 460; height: 54; color: "#120506"
                border.width: 2; border.color: root.denied ? "#ffffff" : pass.activeFocus ? root.red : root.dark
                Txt { x: 16; anchors.verticalCenter: parent.verticalCenter; font.pixelSize: 22; text: ">_" }
                TextInput {
                    id: pass
                    anchors.fill: parent; anchors.leftMargin: 60; anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password; passwordCharacter: "■"
                    color: root.red; selectionColor: root.dark; selectedTextColor: "#ffffff"
                    font.family: "monospace"; font.pixelSize: 20; clip: true
                    focus: true; activeFocusOnTab: true
                    onAccepted: root.login()
                    Keys.onEscapePressed: text = ""
                }
            }
            Txt {
                anchors.horizontalCenter: parent.horizontalCenter
                text: keyboard.capsLock ? "[ BLOQ MAYÚS ACTIVADO ]" : " "
                color: root.light
            }
            Btn {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "[ ENTRAR ]"; font.pixelSize: 22; onClicked: root.login()
            }
        }

        Btn {
            x: 40; y: 1030
            text: "sesión: " + (root.sessions[root.sessionIndex] || "")
            onClicked: root.sessionIndex = (root.sessionIndex + 1) % root.sessions.length
        }
        Txt {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter; y: 1030; color: root.light
            function tick() { text = Qt.formatDateTime(new Date(), "dd.MM.yyyy  //  HH:mm:ss") }
            Component.onCompleted: tick()
            Timer { running: true; repeat: true; interval: 1000; onTriggered: clock.tick() }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 40; y: 1030; spacing: 28
            Btn { text: "suspender"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
            Btn { text: "reiniciar"; visible: sddm.canReboot; onClicked: sddm.reboot() }
            Btn { text: "apagar"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
        }
    }

    Column {
        anchors.fill: parent; opacity: 0.22
        Repeater { model: Math.ceil(root.height / 4)
            Item { width: root.width; height: 4; Rectangle { width: parent.width; height: 1; color: "#000" } } }
    }

    function login() {
        if (busy) return
        busy = true; denied = false
        watchdog.restart()
        sddm.login(users[userIndex], pass.text, sessionIndex)
    }
    function glitch(strength) {
        shift = strength
        for (let i = 0; i < slices.count; i++) {
            slices.itemAt(i).sy = 60 + Math.random() * 480
            slices.itemAt(i).height = 4 + Math.random() * 28
        }
        calm.restart()
    }
    function fail() {
        watchdog.stop()
        busy = false; denied = true
        pass.text = ""; pass.forceActiveFocus()
        rage.restart(); reset.restart()
    }

    Connections {
        target: sddm
        function onLoginFailed() { root.fail() }
        function onLoginSucceeded() { watchdog.stop() }
    }
    Timer { id: watchdog; interval: 15000; onTriggered: root.busy = false }
    Timer { id: calm; interval: 90; onTriggered: root.shift = 0 }
    Timer { id: reset; interval: 2500; onTriggered: root.denied = false }
    Timer {
        running: true; repeat: true; interval: 900
        onTriggered: {
            root.glitch((Math.random() < 0.5 ? -1 : 1) * (6 + Math.random() * 18))
            interval = root.denied ? 120 : 700 + Math.random() * 2600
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
    Component.onCompleted: pass.forceActiveFocus()
}
