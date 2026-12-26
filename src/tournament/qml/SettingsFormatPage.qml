// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2024-2025 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament

FormCard.FormCardPage {
    id: root

    required property Tournament tournament

    title: KI18n.i18nc("@title", "Format")

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Format")
    }
    FormCard.FormCard {
        autoSeparators: true

        FormCard.FormTextDelegate {
            text: KI18n.i18n("Swiss system")
        }

        FormCard.FormSpinBoxDelegate {
            label: KI18n.i18n("Rounds")
            from: 1
            to: 99
            value: root.tournament.numberOfRounds
            onValueChanged: {
                if (root.tournament.numberOfRounds === value) {
                    return;
                }
                root.tournament.numberOfRounds = value;
            }
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Pairings")
    }
    FormCard.FormCard {
        FormCard.FormLinkDelegate {
            text: KI18n.i18n("Pairing engine")
            description: KI18n.i18n("bbpPairings")
            url: "https://github.com/BieremaBoyzProgramming/bbpPairings"
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Time Control")
        actions: [
            Kirigami.Action {
                icon.name: "list-add-symbolic"
                text: KI18n.i18nc("@action:button Add time control period", "Add Period")
                onTriggered: timeControl.addPeriod()
            }
        ]
    }
    FormCard.FormCard {
        autoSeparators: true

        Repeater {
            id: timeControlRepeater

            delegateModelAccess: DelegateModel.ReadWrite
            model: TimeControlModel {
                id: timeControl
                tournament: root.tournament
            }

            TimeControlDelegate {
                timeControlModel: timeControl
                count: timeControlRepeater.count
            }
        }

        FormCard.FormTextDelegate {
            text: timeControl.format
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Tiebreaks")
        actions: [
            Kirigami.Action {
                text: KI18n.i18nc("@action:button", "Add Tiebreak")
                icon.name: "list-add-symbolic"
                onTriggered: function (): void {
                    const dialog = Qt.createComponent("org.kde.chessament.tournament", "AddTiebreakDialog").createObject(root, {
                        "parent": root.Controls.Overlay.overlay,
                        "tournament": root.tournament
                    }) as AddTiebreakDialog;
                    dialog.accepted.connect(() => {
                        tiebreaks.addTiebreak(dialog.tiebreak);
                    });
                    dialog.open();
                }
            }
        ]
    }
    FormCard.FormCard {
        FormCard.FormPlaceholderMessageDelegate {
            text: KI18n.i18nc("@info:status", "No tiebreaks set up yet.")
            icon.name: "view-list-details-symbolic"
            visible: repeater.count === 0
        }

        ListView {
            id: repeater

            implicitHeight: contentHeight
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: false

            Layout.fillWidth: true

            delegateModelAccess: DelegateModel.ReadWrite
            model: TiebreakModel {
                id: tiebreaks
                tournament: root.tournament

                onDataChanged: Controller.areStandingsValid = false
                onRowsInserted: Controller.areStandingsValid = false
                onRowsRemoved: Controller.areStandingsValid = false
                onRowsMoved: Controller.areStandingsValid = false
            }

            move: Transition {
                NumberAnimation {
                    property: "y"
                    duration: Kirigami.Units.shortDuration
                    easing.type: Easing.InOutCubic
                }
            }
            moveDisplaced: Transition {
                NumberAnimation {
                    property: "y"
                    duration: Kirigami.Units.shortDuration
                    easing.type: Easing.InOutCubic
                }
            }

            delegate: Item {
                id: item

                required property int index

                required property string name
                required property bool isConfigurable
                required property var options

                width: repeater.width
                implicitHeight: delegate.implicitHeight

                TiebreakDelegate {
                    id: delegate

                    listView: repeater
                    count: repeater.count
                    tiebreakModel: tiebreaks

                    index: item.index

                    name: item.name
                    isConfigurable: item.isConfigurable
                    options: item.options
                    onOptionsChanged: item.options = options
                }
            }
        }
    }
}
