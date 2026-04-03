// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick.Controls as Controls

import org.kde.ki18n
import org.kde.kirigamiaddons.formcard as FormCard

import org.kde.chessament

FormCard.FormCardDialog {
    id: root

    title: KI18n.i18nc("@title", "Add Account")

    StateGroup {
        id: stateGroup
        states: [
            State {
                name: "authorizing"
                PropertyChanges {
                    serverUrl.visible: false
                    label.visible: true
                    continueButton.visible: false
                }
            }
        ]
    }

    FormCard.FormTextFieldDelegate {
        id: serverUrl
        label: KI18n.i18nc("@label:textbox", "Server URL")
        onTextChanged: {
            AccountManager.isChessamentServer(serverUrl.text).then(function (valid: bool): void {
                continueButton.enabled = valid;
            });
        }
    }

    FormCard.FormTextDelegate {
        id: label
        text: KI18n.i18nc("@info", "Follow the instructions in you web browser.")
        textItem {
            elide: Text.ElideNone
            wrapMode: Text.Wrap
        }
        visible: false
    }

    footer: Controls.DialogButtonBox {
        standardButtons: Controls.Dialog.Cancel

        Controls.Button {
            id: continueButton
            text: KI18n.i18nc("@action:button", "Continue")
            icon.name: "go-next-symbolic"
            enabled: false
            Controls.DialogButtonBox.buttonRole: Controls.DialogButtonBox.ActionRole
            onPressed: function (): void {
                stateGroup.state = "authorizing";

                AccountManager.createAccount(serverUrl.text).then(function (): void {
                    root.close();
                });
            }
        }
    }
}
