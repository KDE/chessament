// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2024 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

import QtQuick
import QtQuick.Controls as Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament

Kirigami.Page {
    id: root

    required property Kirigami.Action newEventAction
    required property Kirigami.Action openEventAction

    globalToolBarStyle: Kirigami.ApplicationHeaderStyle.None

    contentItem: Item {
        ColumnLayout {
            anchors {
                left: parent.left
                right: parent.right
                verticalCenter: parent.verticalCenter
            }

            spacing: Kirigami.Units.mediumSpacing

            Kirigami.Heading {
                text: KI18n.i18nc("@title", "Welcome to Chessament")

                Layout.alignment: Qt.AlignHCenter
            }
            Controls.Label {
                text: KI18n.i18nc("@info", "Chessament is a chess tournament manager")
                wrapMode: Text.WordWrap

                Layout.alignment: Qt.AlignHCenter
                Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            }

            FormCard.FormCard {
                maximumWidth: Kirigami.Units.gridUnit * 20
                Layout.topMargin: Kirigami.Units.largeSpacing * 2

                FormCard.FormButtonDelegate {
                    action: root.newEventAction
                    text: KI18n.i18nc("@action:inmenu", "New tournament…")
                }

                FormCard.FormButtonDelegate {
                    action: root.openEventAction
                    text: KI18n.i18nc("@action:inmenu", "Open Event…")
                }
            }
        }
    }
}
