// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament.tournament

FormCard.FormCardPage {
    id: root

    required property Tournament tournament

    title: KI18n.i18nc("@title Tournament Listings", "Listings")

    FormCard.FormHeader {
        title: KI18n.i18nc("@title Tournament Listings", "Listings")
    }

    FormCard.FormCard {
        autoSeparators: true

        Repeater {
            id: repeater

            delegateModelAccess: DelegateModel.ReadWrite
            model: ListingsModel {
                tournament: root.tournament
            }

            FormCard.FormButtonDelegate {
                id: delegate

                required property int index
                required property Listing listing

                text: listing.name

                onPressed: function (): void {
                    const page = Qt.createComponent("org.kde.chessament.tournament", "CustomizeListingPage");

                    (root.Controls.ApplicationWindow.window as Kirigami.ApplicationWindow).pageStack.layers.push(page, {
                        row: delegate.index,
                        listing: delegate.listing,
                        model: repeater.model
                    });
                }
            }
        }
    }
}
