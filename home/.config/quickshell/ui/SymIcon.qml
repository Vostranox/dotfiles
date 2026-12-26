import QtQuick
import QtCore
import Qt5Compat.GraphicalEffects
import Quickshell
import qs

Item {
    id: root

    property string name
    property int size: 18
    property color color: Theme.text

    implicitWidth: size
    implicitHeight: size

    readonly property string icon: {
        if (!name) return "";
        // Breeze can resolve every battery level to the same opaque circle.
        // Prefer the exact symbolic SVG before allowing theme name fallback.
        const folders = { "selection-mode": "actions", "media-playback-stop": "actions",
                          "view-reveal": "actions", "view-conceal": "actions",
                          "focus-windows": "ui", "video-display": "devices" };
        const folder = folders[name] || "status";
        const svg = StandardPaths.locate(StandardPaths.GenericDataLocation,
            "icons/Adwaita/symbolic/" + folder + "/" + name + "-symbolic.svg");
        return svg.toString() || Quickshell.iconPath(name + "-symbolic", true)
                              || Quickshell.iconPath(name, true);
    }

    Image {
        id: img
        anchors.fill: parent
        source: root.icon
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: false
    }

    ColorOverlay {
        anchors.fill: img
        source: img
        color: root.color
        visible: img.status === Image.Ready
    }
}
