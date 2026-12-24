import QtQuick
import Quickshell
import Quickshell.Services.UPower

BaseWidget {
    id: root

    widgetId: "battery"
    showHeader: false
    implicitWidth: Math.max(88, activeCount * 72 + 9)
    implicitHeight: 98

    widgetX: 40
    widgetY: 288

    function normPct(dev) {
        if (!dev || !dev.isPresent)
            return 0;
        return Math.round(dev.percentage <= 1.0 && dev.percentage > 0 ? dev.percentage * 100 : dev.percentage);
    }

    // 1. Laptop Battery
    readonly property var laptopDev: {
        const list = UPower.devices.values;
        for (let i = 0; i < list.length; i++) {
            if (list[i] && list[i].isLaptopBattery)
                return list[i];
        }
        return UPower.displayDevice;
    }
    readonly property bool laptopPresent: laptopDev && laptopDev.isPresent
    readonly property int laptopPct: normPct(laptopDev)
    readonly property string laptopState: laptopPresent && (laptopDev.state === UPowerDeviceState.Charging || laptopDev.state === UPowerDeviceState.FullyCharged) ? "charging" : "discharging"

    // 2. Bluetooth Headset
    readonly property var headsetDev: {
        const list = UPower.devices.values;
        for (let i = 0; i < list.length; i++) {
            const d = list[i];
            if (d && d.isPresent && (d.type === UPowerDeviceType.Headset || d.type === UPowerDeviceType.Headphones)) {
                return d;
            }
        }
        return null;
    }
    readonly property bool headsetConnected: headsetDev !== null
    readonly property int headsetPct: normPct(headsetDev)
    readonly property string headsetState: headsetConnected && headsetDev.state === UPowerDeviceState.Charging ? "charging" : "discharging"

    // 3. Bluetooth Phone (S23 Ultra)
    readonly property var phoneDev: {
        const list = UPower.devices.values;
        for (let i = 0; i < list.length; i++) {
            const d = list[i];
            if (d && d.isPresent && d.type === UPowerDeviceType.Phone) {
                return d;
            }
        }
        return null;
    }
    readonly property bool phoneConnected: phoneDev !== null
    readonly property int phonePct: normPct(phoneDev)
    readonly property string phoneState: phoneConnected && phoneDev.state === UPowerDeviceState.Charging ? "charging" : "discharging"

    // Click to force-refresh UPower devices
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: {
            if (root.laptopDev)
                root.laptopDev.refresh();
            if (root.headsetDev)
                root.headsetDev.refresh();
            if (root.phoneDev)
                root.phoneDev.refresh();
        }
    }

    // Dynamically fit 1, 2, or 3 active rings while matching 225px when all 3 are connected
    readonly property int activeCount: (root.laptopPresent ? 1 : 0) + (root.headsetConnected ? 1 : 0) + (root.phoneConnected ? 1 : 0)

    Row {
        anchors.centerIn: parent
        spacing: 8

        BatteryRing {
            visible: active
            percentage: root.laptopPct
            state: root.laptopState
            deviceType: "laptop"
            active: root.laptopPresent
        }

        BatteryRing {
            visible: active
            percentage: root.headsetPct
            state: root.headsetState
            deviceType: "headset"
            active: root.headsetConnected
        }

        BatteryRing {
            visible: active
            percentage: root.phonePct
            state: root.phoneState
            deviceType: "phone"
            active: root.phoneConnected
        }
    }
}
