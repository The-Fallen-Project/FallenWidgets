import QtQuick 2.15

/**
 * DateStyle
 *
 * Date-style content for TaskWidget, matching the task page's dark look.
 * - Coral year (same style as the weekday)
 * - Large cream month name (same style as the big day number)
 * - Compact calendar grid where the task list sits on the task page
 * - Monday-first grid, Sunday column in warm red
 * - Selected date in coral, today marked with a coral ring
 * - Month navigation + Today shortcut in the footer
 */
Item {
    id: root

    property date currentDate: new Date()

    readonly property color ink: "#f3ead8"
    readonly property color mutedInk: "#8a7f7d"
    readonly property color accent: "#e87365"
    readonly property color sundayColor: "#e06055"

    property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]

    property var dayInitials: ["M", "T", "W", "T", "F", "S", "S"]

    property int viewYear: currentDate.getFullYear()
    property int viewMonth: currentDate.getMonth()

    readonly property int gridOffset:
        (new Date(viewYear, viewMonth, 1).getDay() + 6) % 7

    readonly property int numDays:
        new Date(viewYear, viewMonth + 1, 0).getDate()

    readonly property int numWeeks:
        Math.ceil((gridOffset + numDays) / 7)

    signal dateSelected(date value)

    function isToday(day) {
        var now = new Date()
        return viewYear === now.getFullYear() &&
               viewMonth === now.getMonth() &&
               day === now.getDate()
    }

    function isSelected(day) {
        return currentDate.getFullYear() === viewYear &&
               currentDate.getMonth() === viewMonth &&
               currentDate.getDate() === day
    }

    function prevMonth() {
        var d = new Date(viewYear, viewMonth - 1, 1)
        viewYear = d.getFullYear()
        viewMonth = d.getMonth()
    }

    function nextMonth() {
        var d = new Date(viewYear, viewMonth + 1, 1)
        viewYear = d.getFullYear()
        viewMonth = d.getMonth()
    }

    function selectDay(day) {
        if (day < 1 || day > numDays)
            return

        var d = new Date(viewYear, viewMonth, day)
        currentDate = d
        dateSelected(d)
    }

    function goToToday() {
        var d = new Date()
        viewYear = d.getFullYear()
        viewMonth = d.getMonth()
        currentDate = d
        dateSelected(d)
    }

    // ---- Year (coral, like the weekday on the task page) ----
    Text {
        id: yearText

        anchors.top: parent.top
        anchors.topMargin: 14
        anchors.horizontalCenter: parent.horizontalCenter

        text: root.viewYear
        color: root.accent

        font.pixelSize: 18
        font.bold: true
    }


    // ---- Month name (cream, like the big day number on the task page) ----
    Text {
        id: monthText

        anchors.top: yearText.bottom
        anchors.topMargin: -12
        anchors.horizontalCenter: parent.horizontalCenter

        text: root.monthNames[root.viewMonth]
        color: root.ink

        // Slightly smaller for 9-letter "September" so it keeps side padding
        font.pixelSize: text.length > 8 ? 37 : 40
        font.weight: Font.Medium
    }

    // ---- Calendar grid ----
    Item {
        id: gridArea

        anchors.top: monthText.bottom
        anchors.topMargin: 2
        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.bottom: footer.top
        anchors.bottomMargin: 3

        readonly property real rowHeight:
            Math.floor((height - 14 - root.numWeeks * 2) / root.numWeeks)

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 2

            // Weekday initials
            Row {
                width: parent.width
                height: 14

                Repeater {
                    model: 7

                    delegate: Item {
                        width: parent.width / 7
                        height: parent.height

                        Text {
                            anchors.centerIn: parent
                            text: root.dayInitials[index]
                            color: index === 6
                                   ? root.sundayColor
                                   : root.mutedInk

                            font.pixelSize: 9
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }

            // Weeks
            Repeater {
                model: root.numWeeks

                delegate: Row {
                    property int weekIndex: index

                    width: parent.width
                    height: gridArea.rowHeight

                    Repeater {
                        model: 7

                        delegate: Item {
                            width: parent.width / 7
                            height: parent.height

                            property int dayNumber:
                                weekIndex * 7 + index - root.gridOffset + 1

                            property bool valid:
                                dayNumber >= 1 &&
                                dayNumber <= root.numDays

                            property bool today:
                                valid && root.isToday(dayNumber)

                            property bool selected:
                                valid && root.isSelected(dayNumber)

                            Rectangle {
                                anchors.centerIn: parent

                                width: Math.min(18, parent.height - 1)
                                height: width
                                radius: width / 2

                                color: selected ? root.accent : "transparent"
                                border.width: today && !selected ? 1.2 : 0
                                border.color: root.accent
                            }

                            Text {
                                anchors.centerIn: parent

                                text: valid ? dayNumber : ""

                                color: selected
                                       ? "#ffffff"
                                       : (today
                                          ? root.accent
                                          : (index === 6
                                             ? root.sundayColor
                                             : root.ink))

                                font.pixelSize: 11
                                font.weight: selected || today
                                             ? Font.DemiBold
                                             : Font.Normal
                            }

                            MouseArea {
                                anchors.fill: parent
                                enabled: valid
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.selectDay(dayNumber)
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- Footer: month navigation, selected date, Today ----
    Item {
        id: footer

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 13
        anchors.rightMargin: 13
        anchors.bottomMargin: 9
        height: 16

        Text {
            id: prevArrow

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter

            text: "‹"
            color: root.ink
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: root.prevMonth()
            }
        }

        Text {
            anchors.left: prevArrow.right
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter

            text: Qt.formatDate(root.currentDate, "ddd, d MMM")
            color: root.mutedInk
            font.pixelSize: 10
        }

        Text {
            id: nextArrow

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            text: "›"
            color: root.ink
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                cursorShape: Qt.PointingHandCursor
                onClicked: root.nextMonth()
            }
        }

        // Subtle pill so Today clearly reads as tappable
        Rectangle {
            id: todayButton

            anchors.right: nextArrow.left
            anchors.rightMargin: 9
            anchors.verticalCenter: parent.verticalCenter

            width: todayLabel.implicitWidth + 14
            height: 16
            radius: 8
            color: todayMouse.containsMouse ? "#3de87365" : "#24e87365"

            Text {
                id: todayLabel

                anchors.centerIn: parent

                text: "Today"
                color: root.accent

                font.pixelSize: 10
                font.weight: Font.DemiBold
            }

            MouseArea {
                id: todayMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.goToToday()
            }
        }
    }
}
