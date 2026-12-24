/*
    SPDX-FileCopyrightText: 2014 Aleix Pol Gonzalez <aleixpol@blue-systems.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

import QtQuick

Item {
    id: root
    property bool debug: false
    property string notification
    signal clearPassword()
    signal notificationRepeated()

    // These are magical properties that kscreenlocker looks for
    property bool viewVisible: false

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    implicitWidth: 800
    implicitHeight: 600

    LockScreenUi {
        anchors.fill: parent
    }

    // computer name along the bottom edge
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 62
        spacing: 18
        Rectangle { width: 240; height: 1; anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: "#8A9BB0" } } }
        Text { text: "GIRDAP"; font.family: "Cinzel"; font.pixelSize: 24; font.letterSpacing: 12; color: "#C9D3DE" }
        Rectangle { width: 240; height: 1; anchors.verticalCenter: parent.verticalCenter
            gradient: Gradient { orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#8A9BB0" } GradientStop { position: 1; color: "transparent" } } }
    }
}
