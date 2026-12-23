import QtQuick
import org.kde.plasma.plasmoid

WallpaperItem {
    id: root
    property real t: 0   // segundos

    Rectangle { anchors.fill: parent; color: "#000" }

    Item {
        width: 1671; height: 941
        anchors.centerIn: parent
        scale: Math.max(root.width / 1671, root.height / 941)

        Image { source: "base.png"; smooth: true }

        component Ring: Image { x: 835.5 - 280; y: 455 - 280; width: 560; height: 560; sourceSize: Qt.size(1120, 1120); smooth: true }
        Ring { source: "r1.svg"; rotation: -root.t * 14 }
        Ring { source: "r2.svg"; rotation: root.t * 24 }
        Ring { source: "r3.svg"; rotation: -root.t * 6 }
        Image { source: "logo.png"; x: 808; y: 691 }
        // aparte: si faltan los sensores de KDE, el anillo sigue funcionando sin datos
        Loader { source: "Hud.qml" }
    }

    // 30 fotogramas por segundo bastan y gastan menos que 60
    Timer { running: true; repeat: true; interval: 33; onTriggered: root.t = (root.t + 0.033) % 360 }
}
