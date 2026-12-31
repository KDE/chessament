// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick

import org.kde.ki18n
import org.kde.kirigamiaddons.actions as Actions

Item {
    id: root

    required property Actions.Application application

    Actions.ActionCollection {
        name: "org.kde.chessament.file"
        text: KI18n.i18nc("@title", "Chessament")
        application: root.application

        Actions.ActionData {
            name: "new_event"
            icon.name: "document-new-symbolic"
            text: KI18n.i18nc("@action:inmenu", "New Event…")
            defaultShortcut: "Ctrl+N"
        }

        Actions.ActionData {
            name: "add_tournament"
            icon.name: "list-add-symbolic"
            text: KI18n.i18nc("@action:inmenu", "Add Tournament…")
        }

        Actions.StandardActionData {
            standardAction: Actions.StandardActionData.Open
        }

        Actions.StandardActionData {
            standardAction: Actions.StandardActionData.SaveAs
        }

        Actions.ActionData {
            name: "import_trf"
            icon.name: "document-import-symbolic"
            text: KI18n.i18nc("@action:inmenu", "Import Tournament Report…")
            defaultShortcut: "Ctrl+I"
        }
    }

    Actions.ActionCollection {
        name: "org.kde.chessament.tournament"
        text: KI18n.i18nc("@title:menu", "Tournament")
        application: root.application

        Actions.ActionData {
            name: "add_player"
            icon.name: "list-add-symbolic"
            text: KI18n.i18nc("@action:intoolbar", "Add Player…")
            defaultShortcut: "Ctrl+A"
        }

        Actions.ActionData {
            name: "export_trf"
            icon.name: "document-export-symbolic"
            text: KI18n.i18nc("@action:inmenu", "Export Tournament Report…")
        }

        Actions.ActionData {
            name: "print_document"
            icon.name: "document-print-symbolic"
            text: KI18n.i18nc("@action:intoolbar", "Print…")
            defaultShortcut: "Ctrl+P"
        }

        Actions.ActionData {
            name: "update_players"
            icon.name: "view-refresh-symbolic"
            text: KI18n.i18nc("@action Update players ratings", "Update ratings…")
        }
    }

    Actions.ActionCollection {
        name: "org.kde.chessament.pairings"
        text: KI18n.i18nc("@title:menu", "Pairings")
        application: root.application

        Actions.ActionData {
            name: "hide_finished_games"
            text: KI18n.i18nc("@option:check", "Hide Finished Games")
            checkable: true
        }
    }

    Actions.ActionCollection {
        name: "org.kde.chessament.tools"
        text: KI18n.i18nc("@title:menu", "Tools")
        application: root.application

        Actions.ActionData {
            name: "rating_calculator"
            text: KI18n.i18nc("@action:inmenu", "Rating Variation Calculator")
        }
    }

    Actions.ActionCollection {
        name: "org.kde.chessament.help"
        text: KI18n.i18nc("@title:menu", "Help")
        application: root.application

        Actions.StandardActionData {
            standardAction: Actions.StandardActionData.HelpContents
        }

        Actions.StandardActionData {
            standardAction: Actions.StandardActionData.ReportBug
        }

        Actions.StandardActionData {
            standardAction: Actions.StandardActionData.Donate
        }
    }
}
