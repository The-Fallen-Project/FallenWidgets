import QtQuick

Item {
    id: ringItem
    width: 64
    height: 76

    property int percentage: 0
    property string state: "unknown"
    property string deviceType: "laptop" // "laptop", "headset", or "phone"
    property bool active: true

    function ringColor() {
        if (ringItem.state === "charging") return "#FF4444"
        if (ringItem.percentage <= 20) return "#E04856"     // Crimson alert when low
        if (ringItem.percentage <= 35) return "#E8A87C"     // Warm amber-peach caution
        return "#F3EAD8"                                    // Crisp warm bone (matches TaskWidget text)

    }

    onPercentageChanged: ringCanvas.requestPaint()
    onStateChanged: ringCanvas.requestPaint()
    onActiveChanged: ringCanvas.requestPaint()
    onDeviceTypeChanged: ringCanvas.requestPaint()

    Canvas {
        id: ringCanvas
        width: 50
        height: 50
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        Component.onCompleted: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            ctx.reset()

            const cx = width / 2
            const cy = height / 2
            const radius = 20
            const lineWidth = 4.6
            const startAngle = -Math.PI / 2
            const endAngle = startAngle + (Math.PI * 2 * (ringItem.percentage / 100))

            // 1. Background track ring
            ctx.beginPath()
            ctx.arc(cx, cy, radius, 0, Math.PI * 2)
            ctx.lineWidth = lineWidth
            ctx.strokeStyle = "#26ffffff"
            ctx.stroke()

            // 2. Active progress arc
            if (ringItem.active && ringItem.percentage > 0) {
                ctx.beginPath()
                ctx.arc(cx, cy, radius, startAngle, endAngle)
                ctx.lineWidth = lineWidth
                ctx.lineCap = "round"
                ctx.strokeStyle = ringItem.ringColor()
                ctx.stroke()
            }

            // 3. Center device vector icon
            const iconColor = ringItem.active ? "#f3ead8" : "#55ffffff"
            ctx.strokeStyle = iconColor
            ctx.fillStyle = iconColor
            ctx.lineCap = "round"
            ctx.lineJoin = "round"

            if (ringItem.deviceType === "laptop") {
                // Laptop screen
                ctx.lineWidth = 1.6
                ctx.beginPath()
                ctx.rect(cx - 6.5, cy - 5.0, 13, 8.5)
                ctx.stroke()

                // Laptop keyboard base
                ctx.beginPath()
                ctx.moveTo(cx - 8.5, cy + 5.2)
                ctx.lineTo(cx + 8.5, cy + 5.2)
                ctx.lineWidth = 1.8
                ctx.stroke()
            } else if (ringItem.deviceType === "headset") {
                // Headphones headband arc
                ctx.lineWidth = 1.7
                ctx.beginPath()
                ctx.arc(cx, cy - 0.5, 6.5, Math.PI, 0, false)
                ctx.stroke()

                // Left & right earcups
                ctx.beginPath()
                ctx.rect(cx - 8.0, cy - 0.8, 3.2, 6.5)
                ctx.rect(cx + 4.8, cy - 0.8, 3.2, 6.5)
                ctx.fill()
            } else if (ringItem.deviceType === "phone") {
                // Smartphone body
                ctx.lineWidth = 1.6
                ctx.beginPath()
                ctx.rect(cx - 4.5, cy - 7.5, 9.0, 15.0)
                ctx.stroke()

                // Top speaker pill / notch
                ctx.beginPath()
                ctx.moveTo(cx - 1.5, cy - 5.2)
                ctx.lineTo(cx + 1.5, cy - 5.2)
                ctx.lineWidth = 1.3
                ctx.stroke()
            }
        }
    }

    // Charging bolt pill at top-right of ring
        // Single-color charging bolt pill at top-right of ring
    Rectangle {
        visible: ringItem.active && ringItem.state === "charging"
        width: 15
        height: 15
        radius: 7.5
        color: "#121215"
        border.width: 1
        border.color: "#E04856"
        anchors.top: ringCanvas.top
        anchors.right: ringCanvas.right
        anchors.topMargin: -1
        anchors.rightMargin: -1

        Canvas {
            anchors.fill: parent
            onPaint: {
                const ctx = getContext("2d")
                ctx.reset()
                const cx = width / 2
                const cy = height / 2

                ctx.fillStyle = "#E04856"
                ctx.beginPath()
                ctx.moveTo(cx + 0.8, cy - 4.2)
                ctx.lineTo(cx - 2.6, cy + 0.4)
                ctx.lineTo(cx - 0.2, cy + 0.4)
                ctx.lineTo(cx - 1.0, cy + 4.2)
                ctx.lineTo(cx + 2.6, cy - 0.4)
                ctx.lineTo(cx + 0.2, cy - 0.4)
                ctx.closePath()
                ctx.fill()
            }
        }
    }


    // Percentage readout underneath the ring
    Text {
        anchors.top: ringCanvas.bottom
        anchors.topMargin: 5
        anchors.horizontalCenter: parent.horizontalCenter
        text: ringItem.active ? (ringItem.percentage + "%") : "--"
        color: ringItem.active ? "#f3ead8" : "#66ffffff"
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }
}
