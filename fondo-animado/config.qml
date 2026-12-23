import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// Opciones del fondo en "Configurar escritorio y fondo de escritorio"
Kirigami.FormLayout {
    id: root
    twinFormLayouts: parentLayout ? [parentLayout] : []
    property var parentLayout
    property string cfg_Variant

    QQC2.ComboBox {
        Kirigami.FormData.label: "Corporación:"
        textRole: "text"; valueRole: "value"
        model: [
            { value: "arasaka", text: "Arasaka" },
            { value: "kiroshi", text: "Kiroshi" },
            { value: "zetatech", text: "Zetatech" }
        ]
        currentIndex: Math.max(0, model.findIndex(m => m.value === root.cfg_Variant))
        onActivated: root.cfg_Variant = currentValue
    }
}
