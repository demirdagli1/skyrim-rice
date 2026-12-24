// Skyrim rice SDDM theme: same look as the lock screen.
import QtQuick
import QtQuick.Controls

Item {
    id: root
    width: 1920; height: 1080

    readonly property color text: "#E5E0D5"
    readonly property color dim: "#A9B4C0"
    readonly property color silver: "#B9C7D6"
    readonly property color line: "#8A9BB0"

    FontLoader { id: cinzel; source: "assets/Cinzel.ttf" }
    FontLoader { id: cormorant; source: "assets/CormorantGaramond.ttf" }
    readonly property string titleFont: cinzel.name || "serif"
    readonly property string bodyFont: cormorant.name || "serif"


    // ---- user and session
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: 0
    readonly property string userName: userList.currentItem ? userList.currentItem.uName : userModel.lastUser
    readonly property string realName: userList.currentItem ? (userList.currentItem.uReal || userList.currentItem.uName) : userModel.lastUser
    // invisible views just to read the models' roles
    ListView { id: userList; width: 1; height: 1; opacity: 0; model: userModel; currentIndex: root.userIndex
               delegate: Item { required property string name; required property string realName
                                property string uName: name; property string uReal: realName } }
    // session names, read through a Repeater so every row is created
    property var sessionNames: []
    Repeater {
        model: sessionModel
        delegate: Item {
            required property int index
            required property string name
            Component.onCompleted: { const a = root.sessionNames.slice(); a[index] = name; root.sessionNames = a; root.pickSession() }
        }
    }
    // SDDM has never run here, so its "last session" means nothing yet: prefer Plasma on Wayland
    property bool sessionPicked: false
    function pickSession() {
        if (sessionPicked) return
        const i = sessionNames.findIndex(n => n && /plasma/i.test(n) && !/x11/i.test(n))
        if (i >= 0) { sessionIndex = i; sessionPicked = true }
    }

    function doLogin() {
        if (busy) return
        busy = true
        message.text = ""
        sddm.login(root.userName, password.text, root.sessionIndex)
    }
    property bool busy: false
    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.text = ""
            message.text = "Wrong password"
            shake.start()
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { message.text = "" }
    }

    // ---- background
    Image {
        anchors.fill: parent
        source: config.background || "assets/wallpaper.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#30000000" }
            GradientStop { position: 0.5; color: "#55000000" }
            GradientStop { position: 1.0; color: "#40000000" }
        }
    }

    // ---- clock, date, divider
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.now = new Date() }
    property date now: new Date()

    Column {
        id: centre
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.17
        spacing: 0

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            font.family: root.titleFont; font.pixelSize: 104
            color: "#DCE3EA"
            style: Text.Raised; styleColor: "#A0000000"
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: -6
            text: Qt.locale("en_GB").toString(root.now, "dddd, d MMMM").toUpperCase()
            font.family: root.titleFont; font.pixelSize: 23; font.letterSpacing: 4
            color: "#EDE8DD"
            style: Text.Raised; styleColor: "#90000000"
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 8
            spacing: 12
            Rectangle { width: 220; height: 1; anchors.verticalCenter: parent.verticalCenter
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: root.silver } } }
            Rectangle { width: 6; height: 6; rotation: 45; color: root.silver; anchors.verticalCenter: parent.verticalCenter }
            Image { source: "assets/emblem.png"; sourceSize: Qt.size(40, 66) }
            Rectangle { width: 6; height: 6; rotation: 45; color: root.silver; anchors.verticalCenter: parent.verticalCenter }
            Rectangle { width: 220; height: 1; anchors.verticalCenter: parent.verticalCenter
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: root.silver } GradientStop { position: 1; color: "transparent" } } }
        }

        // avatar + name
        Item { width: 1; height: 28 }
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: "assets/avatar.png"
            sourceSize: Qt.size(124, 124)
            MouseArea {  // several users: click to cycle
                anchors.fill: parent
                enabled: userModel.count > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.userIndex = (root.userIndex + 1) % userModel.count
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 14
            text: root.realName
            font.family: root.bodyFont; font.pixelSize: 27; font.weight: Font.DemiBold
            color: root.text
            style: Text.Raised; styleColor: "#80000000"
        }

        // password
        Item { width: 1; height: 22 }
        Row {
            id: pwRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            SequentialAnimation {
                id: shake
                NumberAnimation { target: pwRow; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
                NumberAnimation { target: pwRow; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
                NumberAnimation { target: pwRow; property: "anchors.horizontalCenterOffset"; to: -6; duration: 60 }
                NumberAnimation { target: pwRow; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
            }
            TextField {
                id: password
                width: 250; height: 38
                focus: true
                echoMode: TextInput.Password
                passwordCharacter: "•"
                enabled: !root.busy
                placeholderText: "Password…"
                placeholderTextColor: "#8D99A6"
                color: root.text
                font.family: root.bodyFont; font.pixelSize: 18; font.weight: Font.DemiBold
                leftPadding: 14
                background: Rectangle {
                    color: "#CC0B0E14"
                    border.color: password.activeFocus ? root.silver : root.line
                    border.width: 1
                }
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                Component.onCompleted: forceActiveFocus()
            }
            Rectangle {
                width: 38; height: 38
                color: go.containsMouse ? "#3A4B5E" : "#CC0B0E14"
                border.color: go.containsMouse ? root.silver : root.line
                border.width: 1
                Text { anchors.centerIn: parent; text: "›"; font.pixelSize: 30; color: root.text; topPadding: -4 }
                MouseArea { id: go; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.doLogin() }
            }
        }
        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            topPadding: 12
            text: ""
            font.family: root.bodyFont; font.pixelSize: 19; font.weight: Font.DemiBold
            color: "#E0A090"
        }
    }

    // ---- computer name along the bottom
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 62
        spacing: 18
        Rectangle { width: 240; height: 1; anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: root.line } } }
        Text { text: (sddm.hostName || "girdap").toUpperCase(); font.family: root.titleFont; font.pixelSize: 24; font.letterSpacing: 12; color: "#C9D3DE" }
        Rectangle { width: 240; height: 1; anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: root.line } GradientStop { position: 1; color: "transparent" } } }
    }

    // ---- power: shutdown and restart need two presses
    Row {
        id: power
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 44; bottomMargin: 40 }
        spacing: 26
        property string armed: ""
        Timer { id: disarm; interval: 3000; onTriggered: power.armed = "" }
        Repeater {
            model: [
                { key: "off", icon: "ui-power", tip: "Shut down", show: true },
                { key: "reboot", icon: "ui-reboot", tip: "Restart", show: true },
                { key: "sleep", icon: "ui-sleep", tip: "Sleep", show: true }
            ]
            Item {
                id: pb
                required property var modelData
                width: 34; height: 34
                visible: modelData.show
                readonly property bool hot: power.armed === modelData.key
                Image {
                    anchors.fill: parent
                    source: "assets/" + pb.modelData.icon + ".svg"
                    sourceSize: Qt.size(68, 68)
                    opacity: pm.containsMouse || pb.hot ? 1 : 0.8
                }
                Rectangle {
                    visible: pb.hot
                    anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.bottom; anchors.topMargin: 6
                    width: 6; height: 6; rotation: 45; color: "#D46A5A"
                }
                Text {
                    visible: pb.hot || pm.containsMouse
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.top; anchors.bottomMargin: 8
                    text: pb.hot ? "Press again" : pb.modelData.tip
                    font.family: root.bodyFont; font.pixelSize: 16; font.weight: Font.DemiBold
                    color: root.text
                }
                MouseArea {
                    id: pm
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const k = pb.modelData.key
                        if (k === "sleep") { sddm.suspend(); return }
                        if (power.armed !== k) { power.armed = k; disarm.restart(); return }
                        if (k === "off") sddm.powerOff(); else sddm.reboot()
                    }
                }
            }
        }
    }

    // ---- session, bottom-right: click to cycle
    Text {
        anchors { right: parent.right; bottom: parent.bottom; rightMargin: 44; bottomMargin: 46 }
        visible: sessionModel.rowCount() > 1
        text: (root.sessionNames[root.sessionIndex] ?? "") + "  ›"
        font.family: root.bodyFont; font.pixelSize: 18; font.weight: Font.DemiBold
        color: sm.containsMouse ? "#FFFFFF" : root.dim
        MouseArea {
            id: sm
            anchors.fill: parent; anchors.margins: -8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.sessionPicked = true; root.sessionIndex = (root.sessionIndex + 1) % root.sessionNames.length }
        }
    }
}
