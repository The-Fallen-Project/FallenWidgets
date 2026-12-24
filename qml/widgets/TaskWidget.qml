import QtQuick
import Quickshell
import Quickshell.Io

BaseWidget {
    id: root

    showHeader: false
    implicitWidth: 225
    implicitHeight: 234

    property bool dateStyle: false
    property date currentDate: new Date()

    // Move mode state
    property bool moveMode: false
    property int widgetX: 40
    property int widgetY: 40

    // Persistent position storage
    FileView {
        id: posFile
        path: Quickshell.statePath("fallenwidgets/position.json")
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(posFile.text())
                if (typeof data.x === "number") root.widgetX = data.x
                if (typeof data.y === "number") root.widgetY = data.y
            } catch (e) {}
        }
    }

    Component.onCompleted: posFile.reload()

    // ---- Task style content ----
    TaskStyle {
        visible: !root.dateStyle
        anchors.fill: root.content
        anchors.topMargin: 2
        anchors.bottomMargin: 2
        currentDate: root.currentDate
    }

    // ---- Date style content ----
    DateStyle {
        visible: root.dateStyle
        anchors.fill: parent
        currentDate: root.currentDate
    }

    // ---- Style toggle button (top-right) ----
    Rectangle {
        id: styleButton

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: 16
        anchors.rightMargin: 16
        width: 23
        height: 22
        radius: 6
        color: "transparent"
        border.width: 1.4
        border.color: root.dateStyle ? "#e6e1df" : "#f3ead8"

        Column {
            anchors.centerIn: parent
            spacing: 2.6
            Repeater {
                model: 3
                Rectangle {
                    width: 11
                    height: 1.4
                    radius: 0.7
                    color: root.dateStyle ? "#e6e1df" : "#f3ead8"
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.dateStyle = !root.dateStyle
        }
    }

    // ---- Move mode visual outline ----
    Rectangle {
        visible: root.moveMode
        anchors.fill: parent
        radius: 16 // Match BaseWidget's corner radius
        color: "transparent"
        border.width: 1.5
        border.color: "#e06c5c"
        z: 50
    }

    // ---- Right-click: toggle move mode to reposition the widget ----
    MouseArea {
        id: moveMouseArea

        parent: root.moveMode ? root.parent : root
        anchors.fill: parent
        acceptedButtons: Qt.RightButton | Qt.LeftButton
        hoverEnabled: root.moveMode
        cursorShape: root.moveMode ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        z: root.moveMode ? 99 : -1

        property real offsetX: 0
        property real offsetY: 0

        onPressed: (mouse) => {
            if (!root.moveMode && mouse.button === Qt.RightButton) {
                const localPt = mapToItem(root, mouse.x, mouse.y)
                offsetX = localPt.x
                offsetY = localPt.y
                root.moveMode = true
            } else if (root.moveMode) {
                root.moveMode = false
                posFile.setText(JSON.stringify({ x: root.widgetX, y: root.widgetY }))
            }
        }

        onPositionChanged: (mouse) => {
            if (!root.moveMode || !root.parent) return
            if (root.parent.width <= root.implicitWidth || root.parent.height <= root.implicitHeight) return

            const maxX = root.parent.width - root.implicitWidth
            const maxY = root.parent.height - root.implicitHeight
            const newX = Math.max(0, Math.min(maxX, mouse.x - offsetX))
            const newY = Math.max(0, Math.min(maxY, mouse.y - offsetY))

            root.widgetX = Math.round(maxX - newX)
            root.widgetY = Math.round(maxY - newY)
        }
    }

    // ---- Position display (visible while moving) ----
    Text {
        visible: root.moveMode
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        anchors.left: parent.left
        anchors.leftMargin: 12
        text: "Pos: " + root.widgetX + ", " + root.widgetY
        color: "#e06c5c"
        font.pixelSize: 10
    }
}
