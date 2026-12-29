import QtQuick
import Quickshell

// Solarized Dark
Singleton {
    readonly property color bg:         "#002b36" // base03
    readonly property color bgAlt:      Qt.darker(bg, 1.25)
    readonly property color surface:    "#073642" // base02
    readonly property color surfaceHi:  Qt.tint(bg, accent2.alpha(0.16))
    readonly property color text:       "#93a1a1" // base1
    readonly property color textDim:    "#839496" // base0
    readonly property color textStrong: "#eee8d5" // base2
    readonly property color accent:     "#2aa198" // cyan
    readonly property color accent2:    "#268bd2" // blue
    readonly property color urgent:     "#dc322f" // red
    readonly property color warn:       "#b58900" // yellow
    readonly property color border:     Qt.tint(surface, textDim.alpha(0.28))

    // Hyprland uses accent for the active border.
    readonly property color inactiveBorder: border
    readonly property color shadow:         Qt.darker(bg, 2).alpha(0.93)

    readonly property color emptyWorkspace: "#426069"
    readonly property color launcherText:   text
    readonly property color gridBackground: bg.alpha(0.95)
    readonly property color gridHighlight:  surfaceHi

    // Desktop overview
    readonly property color overviewTop:          surface
    readonly property color overviewBottom:       bgAlt
    readonly property color overviewShade:        bgAlt.alpha(0.8)
    readonly property color overviewSearch:       bg.alpha(0.92)
    readonly property color overviewSearchBorder: border
    readonly property color overviewDivider:      accent.alpha(0.3)
    readonly property color desktopPreview:       surface
    readonly property color desktopBorder:        border
    readonly property color desktopHover:         textStrong.alpha(0.08)
    readonly property color desktopDrop:          accent2.alpha(0.35)
    readonly property color desktopDropBorder:    accent2
    readonly property color previewBackground:    bg.alpha(0.7)
    readonly property color previewBorder:        border
}
