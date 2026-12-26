import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Layouts
import qs

RowLayout {
    id: root
    signal submitted(string password)
    signal canceled()
    spacing: 8
    Keys.onEscapePressed: root.canceled()

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 38
        radius: Theme.radius
        color: Theme.bgAlt
        border.color: field.activeFocus ? Theme.accent : Theme.border

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onPressed: field.forceActiveFocus()
        }

        SymIcon {
            id: lock
            anchors { left: parent.left; leftMargin: Theme.gap; verticalCenter: parent.verticalCenter }
            name: "system-lock-screen"
            size: 14
            color: field.activeFocus ? Theme.accent : Theme.textDim
        }

        Controls.TextField {
            id: field
            anchors { left: lock.right; right: reveal.left; top: parent.top; bottom: parent.bottom }
            background: null
            padding: 8
            focus: true
            clip: true
            placeholderText: "Password"
            placeholderTextColor: Theme.textDim
            Accessible.name: "Wi-Fi password"
            echoMode: reveal.pressed ? TextInput.Normal : TextInput.Password
            passwordCharacter: "•"
            passwordMaskDelay: 0
            inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.bg
            font.family: Theme.font; font.pixelSize: Theme.fontSize
            onAccepted: if (join.enabled) join.click()
        }

        Controls.ToolButton {
            id: reveal
            anchors { right: parent.right; rightMargin: 2; verticalCenter: parent.verticalCenter }
            width: 34; height: 34
            padding: 9
            focusPolicy: Qt.NoFocus
            enabled: field.length > 0
            Accessible.name: "Hold to show password"
            contentItem: SymIcon {
                name: reveal.pressed ? "view-conceal" : "view-reveal"
                size: 16
                color: reveal.pressed ? Theme.accent : reveal.hovered ? Theme.text : Theme.textDim
                opacity: reveal.enabled ? 1 : 0.55
            }
            background: null
            HoverHandler { cursorShape: Qt.PointingHandCursor }
        }
    }

    Controls.Button {
        id: join
        text: "Connect"
        enabled: field.length > 0
        implicitHeight: 38
        horizontalPadding: Theme.pad
        font.family: Theme.font; font.pixelSize: Theme.fontSize
        palette.buttonText: enabled ? Theme.bg : Theme.textDim
        background: Rectangle {
            radius: Theme.radius
            color: !join.enabled ? Theme.surfaceHi : join.down ? Qt.darker(Theme.accent, 1.1)
                 : join.hovered ? Qt.lighter(Theme.accent, 1.1) : Theme.accent
            border.color: join.visualFocus ? Theme.textStrong : "transparent"
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        Keys.onReturnPressed: join.click()
        Keys.onEnterPressed: join.click()
        onClicked: root.submitted(field.text)
    }
}
