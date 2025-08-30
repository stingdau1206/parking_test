import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    id: window
    width: 480
    height: 400 // Adjusted height
    visible: true
    title: "TCP Client"

    property string connectionStatus: "Chưa kết nối"
    property color statusColor: "orange"

    Connections {
        target: tcpClient
        function onConnected() {
            connectionStatus = "Kết nối thành công!"
            statusColor = "green"
        }
        function onDisconnected() {
            connectionStatus = "Đã ngắt kết nối."
            statusColor = "red"
        }
        function onErrorOccurred(errorMsg) {
            connectionStatus = "Lỗi: " + errorMsg
            statusColor = "red"
        }
        function onDataReceived(message) {
            console.log("Received from server: " + message)
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10

        // --- Server Connection Area ---
        GroupBox {
            Layout.fillWidth: true
            RowLayout {
                TextField {
                    id: ipInput
                    placeholderText: "IP Server"
                    Layout.fillWidth: true
                    selectByMouse: true
                }
                TextField {
                    id: portInput
                    placeholderText: "Port"
                    Layout.preferredWidth: 80
                    validator: IntValidator { bottom: 1; top: 65535 }
                    selectByMouse: true
                }
                Button {
                    id: connectButton
                    text: "Kết nối"
                    onClicked: {
                        tcpClient.connectToServer(ipInput.text, parseInt(portInput.text))
                    }
                }
            }
        }

        // --- Status Display ---
        Label {
            id: statusLabel
            text: connectionStatus
            color: statusColor
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }

        // --- Message Sending Area ---
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 5

            GroupBox {
                Layout.fillWidth: true
                RowLayout {
                    width: parent.width
                    TextField {
                        id: cardInput
                        placeholderText: "Mã thẻ"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    TextField {
                        id: portForCardInput
                        placeholderText: "Port"
                        Layout.preferredWidth: 80
                        selectByMouse: true
                    }
                    Button {
                        text: "Gửi Thẻ"
                        onClicked: {
                            var msg = { "type": "card", "data": cardInput.text, "port": portForCardInput.text };
                            tcpClient.sendMessage(JSON.stringify(msg));
                            console.log("Sent: " + JSON.stringify(msg))
                        }
                    }
                }
            }

            GroupBox {
                Layout.fillWidth: true
                RowLayout {
                    width: parent.width
                    TextField {
                        id: plateInput
                        placeholderText: "Biển số"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    TextField {
                        id: ipForPlateInput
                        placeholderText: "IP"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    Button {
                        text: "Gửi Biển Số"
                        onClicked: {
                            var msg = { "type": "license_plate", "data": plateInput.text, "ip": ipForPlateInput.text };
                            tcpClient.sendMessage(JSON.stringify(msg));
                            console.log("Sent: " + JSON.stringify(msg))
                        }
                    }
                }
            }

            GroupBox {
                Layout.fillWidth: true
                RowLayout {
                    width: parent.width
                    TextField {
                        id: qrInput
                        placeholderText: "Chuỗi QR"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    TextField {
                        id: portForQrInput
                        placeholderText: "Port"
                        Layout.preferredWidth: 80
                        selectByMouse: true
                    }
                    Button {
                        text: "Gửi QR"
                        onClicked: {
                            var msg = { "type": "qr", "data": qrInput.text, "port": portForQrInput.text };
                            tcpClient.sendMessage(JSON.stringify(msg));
                            console.log("Sent: " + JSON.stringify(msg))
                        }
                    }
                }
            }

            GroupBox {
                Layout.fillWidth: true
                RowLayout {
                    width: parent.width
                    CheckBox {
                        id: methodSwitch
                        text: "Use CARD"
                        checked: false
                    }
                    TextField {
                        id: validateInput
                        placeholderText: methodSwitch.checked ? "Card Number" : "QR Code"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    Button {
                        text: "Gửi Validate"
                        onClicked: {
                            var msg;
                            if (methodSwitch.checked) {
                                msg = { "type": "validate", "method": "CARD", "cardNumber": validateInput.text };
                            } else {
                                msg = { "type": "validate", "method": "QR", "qrCode": validateInput.text };
                            }
                            tcpClient.sendMessage(JSON.stringify(msg));
                            console.log("Sent: " + JSON.stringify(msg))
                        }
                    }
                }
            }

            GroupBox {
                Layout.fillWidth: true
                RowLayout {
                    width: parent.width
                    TextField {
                        id: rawInput
                        placeholderText: "Dữ liệu thô"
                        Layout.fillWidth: true
                        selectByMouse: true
                    }
                    Button {
                        text: "Gửi"
                        onClicked: {
                            tcpClient.sendMessage(rawInput.text);
                            console.log("Sent Raw: " + rawInput.text)
                        }
                    }
                }
            }
        }
    }
}
