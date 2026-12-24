import QtQuick
import Quickshell
import Quickshell.Wayland
import "qml/widgets"

ShellRoot {
    id: root

    property bool anyWidgetMoving: tasks.moveMode || batterywid.moveMode || weatherwid.moveMode

    PanelWindow {
        id: desktopCanvas
        color: "transparent"

        WlrLayershell.layer: root.anyWidgetMoving ? WlrLayer.Overlay : WlrLayer.Bottom
        WlrLayershell.namespace: "fallenwidgets"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        // Clicks pass through empty space, while both widgets remain interactive
        mask: Region {
            item: root.anyWidgetMoving ? desktopCanvas.contentItem : null
            regions: [
                Region { item: tasks },
                Region { item: batterywid },
                Region { item: weatherwid }
            ]
        }

        TaskWidget {
            id: tasks
            x: Math.max(0, desktopCanvas.width - implicitWidth - widgetX)
            y: Math.max(0, desktopCanvas.height - implicitHeight - widgetY)
        }

        // Replace `SecondWidget` with your second component's name
        BatteryWidget {
            id: batterywid
            x: Math.max(0, desktopCanvas.width - implicitWidth - widgetX)
            y: Math.max(0, desktopCanvas.height - implicitHeight - widgetY)
        }

        WeatherWidget {
            id: weatherwid
            x: Math.max(0, desktopCanvas.width - implicitWidth - widgetX)
            y: Math.max(0, desktopCanvas.height - implicitHeight - widgetY)
        }
    }
}
