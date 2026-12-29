import QtQuick
import Quickshell

// Gruber Material Dark Intense
Singleton {
    readonly property color bg:         "#181818"
    readonly property color bgAlt:      "#141414"
    readonly property color surface:    "#282828"
    readonly property color surfaceHi:  "#353a39"
    readonly property color text:       "#c8c8d5"
    readonly property color textDim:    "#8a8a95"
    readonly property color textStrong: text
    readonly property color accent:     "#95a99f"
    readonly property color accent2:    "#96a6c8"
    readonly property color urgent:     "#e45457"
    readonly property color warn:       "#e5a458"
    readonly property color border:     "#3e3b3c"

    // Hyprland uses accent for the active border.
    readonly property color inactiveBorder: surface
    readonly property color shadow:         "#ee1a1a1a"

    readonly property color emptyWorkspace: "#515157"
    readonly property color launcherText:   textDim
    readonly property color gridBackground: bg.alpha(0.9)
    readonly property color gridHighlight:  surface

    // Desktop overview
    readonly property color overviewTop:          "#303b38"
    readonly property color overviewBottom:       "#141617"
    readonly property color overviewShade:        "#99111213"
    readonly property color overviewSearch:       "#d91a1c1c"
    readonly property color overviewSearchBorder: "#59605e"
    readonly property color overviewDivider:      accent.alpha(0.26)
    readonly property color desktopPreview:       "#34413d"
    readonly property color desktopBorder:        "#48534e"
    readonly property color desktopHover:         "#14ffffff"
    readonly property color desktopDrop:          accent.alpha(0.345)
    readonly property color desktopDropBorder:    text
    readonly property color previewBackground:    bg.alpha(0.69)
    readonly property color previewBorder:        "#504e5551"
}
