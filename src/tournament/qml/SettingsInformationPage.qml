// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2024 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament.tournament

FormCard.FormCardPage {
    id: root

    required property Tournament tournament

    title: KI18n.i18nc("@title", "Information")

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Basic details")
    }
    FormCard.FormCard {
        autoSeparators: true

        FormCard.FormTextFieldDelegate {
            id: name
            label: KI18n.i18nc("@label:textbox", "Tournament name")
            text: root.tournament.name
            onEditingFinished: {
                root.tournament.name = text;
            }
        }

        FormCard.FormTextFieldDelegate {
            label: KI18n.i18nc("@label:textbox", "Location")
            text: root.tournament.location
            onEditingFinished: {
                root.tournament.location = text;
            }
        }

        FormCard.FormTextFieldDelegate {
            id: federation
            label: KI18n.i18nc("@label:textbox", "Federation")
            text: root.tournament.federation
            onEditingFinished: {
                root.tournament.federation = text;
            }
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title:group", "Arbiters")
        actions: [
            Kirigami.Action {
                icon.name: "list-add-symbolic"
                text: KI18n.i18nc("@action:button", "Add Arbiter")
                onTriggered: arbitersModel.addArbiter()
            }
        ]
    }
    FormCard.FormCard {
        autoSeparators: true

        FormCard.FormPlaceholderMessageDelegate {
            text: KI18n.i18nc("@info:status", "No arbiters yet.")
            icon.name: "view-list-details-symbolic"
            visible: repeater.count === 0
        }

        Repeater {
            id: repeater
            model: ArbitersModel {
                id: arbitersModel
                tournament: root.tournament
            }
            delegateModelAccess: DelegateModel.ReadWrite
            delegate: ArbiterDelegate {
                onDeleteArbiter: row => arbitersModel.deleteArbiter(row)
            }
        }
    }

    FieldSaverHack {}
}
