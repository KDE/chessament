// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

import QtQuick
import QtQuick.Controls as QQC2

import org.kde.ki18n
import org.kde.kirigamiaddons.formcard as FormCard

FormCard.FormCardDialog {
    id: root

    signal create(name: string, rounds: int)

    title: KI18n.i18nc("@title", "Add Tournament")
    standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel

    onAccepted: root.create(name.text, rounds.value)

    FormCard.FormTextFieldDelegate {
        id: name
        label: KI18n.i18nc("@label:textbox tournament name", "Name:")
    }

    FormCard.FormTextDelegate {
        text: KI18n.i18nc("@label", "Format")
        description: KI18n.i18nc("@label", "Swiss system")
    }

    FormCard.FormSpinBoxDelegate {
        id: rounds
        label: KI18n.i18nc("@label", "Number of rounds")
        from: 1
        to: 99
        value: 8
    }
}
