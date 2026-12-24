import QtQuick 2.15
import QtQuick.Window 2.15
import "widgets"

Window {
    id: shell
    visible: true
    width: 40 + tasks.implicitWidth + 40
    height: 40 + tasks.implicitHeight + 40
    flags: Qt.FramelessWindowHint | Qt.Tool |
           Qt.WindowStaysOnBottomHint | Qt.WindowDoesNotAcceptFocus
    color: "transparent"

    // Widgets live here. Positioned absolutely on the canvas.
    Item {
        id: widgetCanvas
        anchors.fill: parent

        TaskWidget {
            id: tasks
            x: 40
            y: 40
        }
    }

    // NOTE: placement is handled by the Hyprland window rule in
    // ~/.config/hypr/hyprland.lua (float + move to bottom-right).
    // On Wayland, client-requested window positions are ignored.
}
