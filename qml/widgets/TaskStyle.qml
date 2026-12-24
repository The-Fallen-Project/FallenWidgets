
import QtQuick 2.15

/**
 * TaskStyle
 *
 * Task-style content for TaskWidget.
 * - Coral weekday
 * - Dominant day number
 * - Left-aligned task list
 * - Interactive checkboxes
 * - Completed tasks are muted and struck through
 */
Item {
    id: root

    property date currentDate: new Date()
    property color accent: "#e87365"
    property color ink: "#f3ead8"
    property color mutedInk: "#8a7f7d"
    property int currentIndex: -1

    ListModel {
        id: taskModel

        ListElement { text: "task"; done: false }
        ListElement { text: "task2"; done: true }
    }

    function toggleTask(i) {
        taskModel.setProperty(i, "done", !taskModel.get(i).done);
    }

    // ---- Weekday ----
    Text {
        id: weekdayText

        anchors.top: parent.top
        anchors.topMargin: 9
        anchors.horizontalCenter: parent.horizontalCenter

        text: Qt.formatDate(root.currentDate, "dddd")
        color: root.accent

        font.pixelSize: 18
        font.bold: true
    }

    // ---- Big day number ----
    Text {
        id: bigDay

        anchors.top: weekdayText.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: -13

        text: root.currentDate.getDate()
        color: root.ink

        font.pixelSize: 61
        font.weight: Font.Medium
    }

    // ---- Task heading ----
    Row {
        id: taskHeading

        anchors.top: bigDay.bottom
        anchors.topMargin: -6
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6

        Text {
            text: "Tasks"
            color: root.ink
            font.pixelSize: 13
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: {
                var completed = 0;

                for (var i = 0; i < taskModel.count; i++) {
                    if (taskModel.get(i).done)
                        completed++;
                }

                return completed + " / " + taskModel.count;
            }
            anchors.verticalCenter: parent.verticalCenter
            color: root.mutedInk
            font.pixelSize: 10
        }
    }

    // ---- Tasks ----
    ListView {
        id: taskList

        anchors.top: taskHeading.bottom
        anchors.topMargin: 5
        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 5

        model: taskModel
        interactive: false
        clip: true
        spacing: 3

        delegate: Item {
            id: taskItem

            width: taskList.width
            height: 34

            property string label: text
            property bool completed: done

            // Selected task highlight
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: 7

                color: index === root.currentIndex
                       ? "#1cf3ead8"
                       : "transparent"
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: taskHeading.x - taskList.x
                anchors.verticalCenter: parent.verticalCenter
                spacing: 9

                // Checkbox
                Rectangle {
                    id: checkbox

                    anchors.verticalCenter: parent.verticalCenter

                    width: 17
                    height: 17
                    radius: 5

                    color: taskItem.completed
                           ? "#29201f"
                           : "transparent"

                    border.width: 1.4
                    border.color: taskItem.completed
                                  ? root.mutedInk
                                  : root.ink

                    Text {
                        visible: taskItem.completed
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1

                        text: "✓"
                        color: root.mutedInk

                        font.pixelSize: 11
                        font.bold: true
                    }
                }

                // Task label
                Text {
                    anchors.verticalCenter: parent.verticalCenter

                    text: taskItem.label
                    color: taskItem.completed
                           ? root.mutedInk
                           : root.ink

                    font.pixelSize: 15
                    font.strikeout: taskItem.completed
                }
            }

            MouseArea {
                anchors.fill: parent

                onClicked: {
                    root.currentIndex = index;
                    root.toggleTask(index);
                }
            }
        }
    }
}
