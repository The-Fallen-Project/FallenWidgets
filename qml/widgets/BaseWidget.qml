import QtQuick
import Quickshell
import Quickshell.Io

/**
 * BaseWidget
 *
 * Reusable panel chrome: semi-transparent background, rounded border,
 * title bar, separator line, content area, and right-click drag positioning.
 *
 * Derived widgets populate `content` with their own UI.
 */
Rectangle {
    id: root

    property string title: "Widget"
    property alias content: contentArea
    property bool showHeader: true

    // ---- Shared positioning & drag-to-move properties ----
    property string widgetId: "default"
    property bool moveMode: false
    property int widgetX: 40
    property int widgetY: 40

    implicitWidth: 300
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight
        color: "#A60D0D10"          // Deep charcoal tint matching your bar pills
    radius: 14
    border.width: 1
    border.color: "#2Effffff"   // Crisp, subtle hairline edge


    // Persistent position storage per widgetId
    FileView {
        id: posFile
        path: Quickshell.statePath("fallenwidgets/" + root.widgetId + "_position.json")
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

    // Title bar
    Text {
        id: titleText
        visible: root.showHeader
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.topMargin: 8
        anchors.leftMargin: 11
        text: root.title
        color: "white"
        font.pixelSize: 10
        font.bold: true
    }

    // Separator line
    Rectangle {
        id: separator
        visible: root.showHeader
        anchors.top: titleText.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 4
        anchors.leftMargin: 11
        anchors.rightMargin: 11
        height: 1
        color: root.border.color
    }

    // Content area filled by derived widgets
    Item {
        id: contentArea
        anchors.top: root.showHeader ? separator.bottom : parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.topMargin: root.showHeader ? 7 : 11
        anchors.bottomMargin: 7
    }

    // Visual outline while moving
    Rectangle {
        visible: root.moveMode
        anchors.fill: parent
        radius: root.radius
        color: "transparent"
        border.width: 1.5
        border.color: "#e06c5c"
        z: 50
    }

    // Right-click to toggle move mode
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

    // Position badge while moving
    Text {
        visible: root.moveMode
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        anchors.left: parent.left
        anchors.leftMargin: 10
        text: "Pos: " + root.widgetX + ", " + root.widgetY
        color: "#e06c5c"
        font.pixelSize: 10
        z: 51
    }
}
