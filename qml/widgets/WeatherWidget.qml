import QtQuick
import Quickshell
import Quickshell.Io

BaseWidget {
    id: root

    widgetId: "weather"
    showHeader: false
    implicitWidth: 225
    implicitHeight: 274

    // Default position above BatteryWidget
    widgetX: 40
    widgetY: 402

    // Transparent root so the 3 stacked cards have crisp gaps between them (like your reference)
    color: "transparent"
    border.width: 0

    // Cities list (click any secondary pill to swap it to the main top card!)
    property int activeIndex: 0
    property var cities: [
        {
            name: "Patiala",
            lat: 30.3398,
            lon: 76.3869,
            temp: "--",
            code: -1,
            isDay: true,
            wind: "--",
            vis: "--",
            hum: "--",
            aqi: "--",
            time: "--:--",
            loaded: false
        },
        {
            name: "Chandigarh",
            lat: 30.7333,
            lon: 76.7794,
            temp: "--",
            code: -1,
            isDay: true,
            wind: "--",
            vis: "--",
            hum: "--",
            aqi: "--",
            time: "--:--",
            loaded: false
        },
        {
            name: "New Delhi",
            lat: 28.6139,
            lon: 77.2090,
            temp: "--",
            code: -1,
            isDay: true,
            wind: "--",
            vis: "--",
            hum: "--",
            aqi: "--",
            time: "--:--",
            loaded: false
        }
    ]

    function conditionLabel(code) {
        if (code === 0)
            return "Clear";
        if (code === 1 || code === 2)
            return "Partly Cloudy";
        if (code === 3)
            return "Overcast";
        if (code === 45 || code === 48)
            return "Foggy";
        if (code >= 51 && code <= 67)
            return "Rain";
        if (code >= 71 && code <= 77)
            return "Snow";
        if (code >= 80 && code <= 82)
            return "Showers";
        if (code >= 95)
            return "Thunderstorm";
        return "Loading";
    }

    function refreshWeather() {
        weatherProc.running = true;
        aqiProc.running = true;
    }

    Process {
        id: weatherProc
        command: [
            "curl", "-s",
            "https://api." + "https://open-meteo.com"
            + "?latitude=" + root.cities.map(c => c.lat).join(",")
            + "&longitude=" + root.cities.map(c => c.lon).join(",")
            + "&current=temperature_2m,relative_humidity_2m,is_day,weather_code,wind_speed_10m"
            + "&hourly=visibility&timezone=auto&forecast_days=1"
        ]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(this.text);
                    const arr = Array.isArray(parsed) ? parsed : [parsed];
                    const hr = new Date().getHours();
                    const nowStr = Qt.formatTime(new Date(), "hh:mm AP");
                    let updated = root.cities.slice();

                    for (let i = 0; i < arr.length && i < updated.length; i++) {
                        const d = arr[i];
                        if (d && d.current) {
                            updated[i].temp = "" + Math.round(d.current.temperature_2m);
                            updated[i].hum = Math.round(d.current.relative_humidity_2m) + "%";
                            updated[i].isDay = d.current.is_day === 1;
                            updated[i].code = d.current.weather_code;
                            updated[i].wind = Math.round(d.current.wind_speed_10m) + " km/h";
                            if (d.hourly && d.hourly.visibility && d.hourly.visibility[hr] !== undefined) {
                                updated[i].vis = (Math.round((d.hourly.visibility[hr] / 1000) * 10) / 10) + " km";
                            }
                            updated[i].time = nowStr;
                            updated[i].loaded = true;
                        }
                    }
                    root.cities = updated;
                    orbCanvas.requestPaint();
                } catch (e) {}
            }
        }
    }

    Process {
        id: aqiProc
                command: [
            "curl", "-s",
            ["https://open-meteo.com", "/v1/forecast",
             "?latitude=" + root.cities.map(c => c.lat).join(","),
             "&longitude=" + root.cities.map(c => c.lon).join(","),
             "&current=temperature_2m,relative_humidity_2m,is_day,weather_code,wind_speed_10m",
             "&hourly=visibility&timezone=auto&forecast_days=1"].join("")
        ]

        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(this.text);
                    const arr = Array.isArray(parsed) ? parsed : [parsed];
                    let updated = root.cities.slice();
                    for (let i = 0; i < arr.length && i < updated.length; i++) {
                        if (arr[i] && arr[i].current && arr[i].current.us_aqi !== undefined) {
                            updated[i].aqi = "" + Math.round(arr[i].current.us_aqi);
                        }
                    }
                    root.cities = updated;
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 1
        running: true
        repeat: true
        onTriggered: root.refreshWeather()
    }

    readonly property var mainCity: root.cities[root.activeIndex]

    Column {
        anchors.fill: parent
        spacing: 6

        // ============================================================
        // 1. TOP FEATURED CITY CARD (Detailed View + Glowing Orb)
        // ============================================================
        Rectangle {
            width: parent.width
            height: 158
            radius: 16
            color: "#A60D0D10"
            border.width: 1
            border.color: "#2Effffff"

            MouseArea {
                anchors.fill: parent
                enabled: !root.moveMode
                acceptedButtons: Qt.LeftButton
                onClicked: root.refreshWeather()
            }

            // Top-Left: City + Condition • Time
            Column {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.topMargin: 13
                anchors.leftMargin: 15
                spacing: 2

                Text {
                    text: root.mainCity.name
                    color: "#F3EAD8"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                }

                Text {
                    text: root.conditionLabel(root.mainCity.code) + " • " + root.mainCity.time
                    color: "#8a7f7d"
                    font.pixelSize: 10
                }
            }

            // Top-Right: Glowing Sun / Moon Orb
            Canvas {
                id: orbCanvas
                width: 30
                height: 30
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.topMargin: 12
                anchors.rightMargin: 15
                Component.onCompleted: requestPaint()

                onPaint: {
                    const ctx = getContext("2d");
                    ctx.reset();
                    const cx = width / 2;
                    const cy = height / 2;

                    const grad = ctx.createRadialGradient(cx - 3, cy - 3, 2, cx, cy, 13);
                    if (root.mainCity.isDay && root.mainCity.code <= 2) {
                        grad.addColorStop(0, "#F3EAD8");
                        grad.addColorStop(1, "#E04856");
                    } else {
                        grad.addColorStop(0, "#E04856");
                        grad.addColorStop(1, "#3A1218");
                    }
                    ctx.fillStyle = grad;
                    ctx.beginPath();
                    ctx.arc(cx, cy, 12.5, 0, Math.PI * 2);
                    ctx.fill();
                }
            }

            // Bottom-Left: 2x2 Metrics Grid with Mini Vector Icons
            Grid {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.leftMargin: 15
                anchors.bottomMargin: 13
                columns: 2
                columnSpacing: 12
                rowSpacing: 9

                // 1. Wind
                Column {
                    spacing: 2
                    Text {
                        text: "Wind"
                        color: "#8a7f7d"
                        font.pixelSize: 10
                    }
                    Row {
                        spacing: 4
                        Canvas {
                            width: 11
                            height: 11
                            anchors.verticalCenter: parent.verticalCenter
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.strokeStyle = "#E04856";
                                ctx.lineWidth = 1.2;
                                ctx.lineCap = "round";
                                ctx.beginPath();
                                ctx.moveTo(1, 3.5);
                                ctx.lineTo(8.5, 3.5);
                                ctx.moveTo(2, 6.0);
                                ctx.lineTo(10, 6.0);
                                ctx.moveTo(1, 8.5);
                                ctx.lineTo(6.5, 8.5);
                                ctx.stroke();
                            }
                        }
                        Text {
                            text: root.mainCity.wind
                            color: "#F3EAD8"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }

                // 2. Visibility
                Column {
                    spacing: 2
                    Text {
                        text: "Visibility"
                        color: "#8a7f7d"
                        font.pixelSize: 10
                    }
                    Row {
                        spacing: 4
                        Canvas {
                            width: 11
                            height: 11
                            anchors.verticalCenter: parent.verticalCenter
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.strokeStyle = "#E04856";
                                ctx.lineWidth = 1.2;
                                ctx.beginPath();
                                ctx.arc(4, 6.5, 2.2, Math.PI * 0.5, Math.PI * 1.5);
                                ctx.arc(6.5, 5.2, 2.6, Math.PI, 0);
                                ctx.arc(8.5, 6.8, 1.8, Math.PI * 1.5, Math.PI * 0.5);
                                ctx.closePath();
                                ctx.stroke();
                            }
                        }
                        Text {
                            text: root.mainCity.vis
                            color: "#F3EAD8"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }

                // 3. Air quality
                Column {
                    spacing: 2
                    Text {
                        text: "Air quality"
                        color: "#8a7f7d"
                        font.pixelSize: 10
                    }
                    Row {
                        spacing: 4
                        Canvas {
                            width: 11
                            height: 11
                            anchors.verticalCenter: parent.verticalCenter
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.fillStyle = "#E04856";
                                ctx.beginPath();
                                ctx.arc(3, 6.5, 1.2, 0, Math.PI * 2);
                                ctx.fill();
                                ctx.beginPath();
                                ctx.arc(6, 4.0, 1.2, 0, Math.PI * 2);
                                ctx.fill();
                                ctx.beginPath();
                                ctx.arc(8.5, 7.0, 1.2, 0, Math.PI * 2);
                                ctx.fill();
                            }
                        }
                        Text {
                            text: root.mainCity.aqi
                            color: "#F3EAD8"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }
                // 4. Humidity
                Column {
                    spacing: 2
                    Text {
                        text: "Humidity"
                        color: "#8a7f7d"
                        font.pixelSize: 10
                    }
                    Row {
                        spacing: 4
                        Canvas {
                            width: 11
                            height: 11
                            anchors.verticalCenter: parent.verticalCenter
                            onPaint: {
                                const ctx = getContext("2d");
                                ctx.reset();
                                ctx.strokeStyle = "#E04856";
                                ctx.lineWidth = 1.2;
                                ctx.lineJoin = "round";
                                ctx.beginPath();
                                ctx.moveTo(5.5, 2.0);
                                ctx.lineTo(8.5, 7.2);
                                ctx.arc(5.5, 7.2, 3.0, 0, Math.PI);
                                ctx.closePath();
                                ctx.stroke();
                            }
                        }
                        Text {
                            text: root.mainCity.hum
                            color: "#F3EAD8"
                            font.pixelSize: 10
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
            // Bottom-Right: Big Temperature Readout
            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: 15
                anchors.bottomMargin: 10
                spacing: 1
                Text {
                    text: root.mainCity.temp
                    color: "#F3EAD8"
                    font.pixelSize: 36
                    font.weight: Font.DemiBold
                    lineHeight: 0.9
                }
                Text {
                    text: "°C"
                    color: "#E04856"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    anchors.top: parent.top
                    anchors.topMargin: 4
                }
            }
        }
        // ============================================================
        // 2. STACKED SECONDARY CITY PILLS (Click any row to promote it!)
        // ============================================================
        Repeater {
            model: root.cities.length
            Rectangle {
                required property int index
                visible: index !== root.activeIndex
                width: parent.width
                height: 52
                radius: 15
                // Subtle warm crimson-charcoal tint variation between stacked pills
                color: index % 2 === 1 ? "#B8190D10" : "#A60D0D10"
                border.width: 1
                border.color: "#2Effffff"
                MouseArea {
                    anchors.fill: parent
                    enabled: !root.moveMode
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.activeIndex = index;
                        orbCanvas.requestPaint();
                    }
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text {
                        text: root.cities[index].name
                        color: "#F3EAD8"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.conditionLabel(root.cities[index].code)
                        color: "#8a7f7d"
                        font.pixelSize: 10
                    }
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text {
                        text: root.cities[index].temp
                        color: "#F3EAD8"
                        font.pixelSize: 26
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: "°C"
                        color: "#E04856"
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        anchors.top: parent.top
                        anchors.topMargin: 3
                    }
                }
            }
        }
    }
}
