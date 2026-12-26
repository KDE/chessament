// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament.tournament

FormCard.FormCardPage {
    id: root

    required property int row
    required property Listing listing

    required property ListingsModel model

    title: KI18n.i18nc("@title", "Customize Listing")

    topPadding: Kirigami.Units.largeSpacing

    FormCard.FormCard {
        FormCard.FormTextFieldDelegate {
            label: KI18n.i18nc("@label Listing's Name", "Name")
            text: root.listing.name
            readOnly: true
        }
    }

    FormCard.FormHeader {
        title: KI18n.i18nc("@title Listing's Columns", "Columns")
    }
    FormCard.FormCard {
        autoSeparators: true

        Repeater {
            model: root.listing.columns

            FormCard.FormTextDelegate {
                id: delegate

                required property int index
                required property string name
                required property bool show

                text: delegate.name

                trailing: RowLayout {
                    Controls.Button {
                        text: checked ? KI18n.i18nc("@action:button", "Hide Column") : KI18n.i18nc("@action:button", "Show Column")
                        icon.name: "show_table_row-symbolic"
                        display: Controls.Button.IconOnly
                        checkable: true
                        checked: delegate.show
                        onToggled: root.model.setColumnProperty(root.row, delegate.index, "show", checked)
                    }
                }
            }
        }
    }
}
