// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2024-2026 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtCore
import QtQml
import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Dialogs as Dialogs

import org.kde.ki18n
import org.kde.kitemmodels as KItemModels
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as Components

import org.kde.chessament

TablePage {
    id: root

    property int round: Math.max(1, Controller.tournament.currentRound)

    Kirigami.ColumnView.fillWidth: true

    onColumnClicked: function (index: int): void {
        if (root.sortColumn === index) {
            root.sortOrder = root.sortOrder === Qt.AscendingOrder ? Qt.DescendingOrder : Qt.AscendingOrder;
        } else {
            root.sortColumn = index;
        }
    }

    model: KItemModels.KSortFilterProxyModel {
        id: proxyModel
        sourceModel: Controller.standingsModel

        sortColumn: root.sortColumn
        sortOrder: root.sortOrder
    }

    content.visible: Controller.tournament.currentRound > 0

    function defaultColumnWidth(column: int): int {
        if (column >= 4) {
            return 70;
        }
        const widths = [55, 55, 55, 300];
        return widths[column];
    }

    Dialogs.FileDialog {
        id: saveDialog
        fileMode: Dialogs.FileDialog.SaveFile
        nameFilters: [KI18n.i18nc("@label:listbox", "PDF document (*.pdf)")]
        currentFolder: StandardPaths.standardLocations(StandardPaths.HomeLocation)[0]
        onAccepted: Controller.saveStandingsDocument(selectedFile, root.round)
    }

    function openPlayerDetails(): void {
        const index = proxyModel.mapToSource(root.tableView.selectionModel.currentIndex);
        const player = root.model.sourceModel.data(index, StandingsModel.Player);
        const dialog = Qt.createComponent("org.kde.chessament", "PlayerDetails").createObject(root.Controls.ApplicationWindow.window, {
            "window": root.Controls.ApplicationWindow.window,
            "tournament": Controller.tournament,
            "player": player
        }) as PlayerDetails;
        dialog.open();
    }

    actions: [
        Kirigami.Action {
            id: printAction
            ActionCollection.action: "print_document"
            ActionCollection.collection: "org.kde.chessament.tournament"
            enabled: root.visible && root.content.visible
            onTriggered: Controller.printStandingsDocument(root.round)
        },
        Kirigami.Action {
            icon.name: "document-export-symbolic"
            text: KI18n.i18nc("@action:intoolbar", "Export as PDF…")
            enabled: root.content.visible
            onTriggered: saveDialog.open()
        },
        Kirigami.Action {
            displayHint: Kirigami.DisplayHint.KeepVisible
            displayComponent: Controls.ComboBox {
                id: roundSelector
                enabled: root.content.visible
                model: Math.max(1, Controller.tournament.currentRound)
                currentIndex: root.round - 1
                displayText: {
                    if (currentIndex === roundSelector.count - 1) {
                        return KI18n.i18nc("@item:inlistbox", "Final Standings");
                    }
                    return KI18n.i18ncp("@item:inlistbox Standings After Round %1", "After Round %1", "After Round %1", currentIndex + 1);
                }
                flat: true
                delegate: Controls.ItemDelegate {
                    required property int index

                    text: {
                        if (index === roundSelector.count - 1) {
                            return KI18n.i18nc("@item:inlistbox", "Final Standings");
                        }
                        return KI18n.i18ncp("@item:inlistbox Standings After Round %1", "After Round %1", "After Round %1", index + 1);
                    }
                    highlighted: roundSelector.highlightedIndex === index
                }
                onActivated: index => {
                    if (root.round !== index + 1) {
                        root.tableView.selectionModel.clear();
                        root.round = index + 1;
                        Controller.reloadStandings(root.round);
                    }
                }
            }
        }
    ]

    Connections {
        target: Controller

        function onAreStandingsValidChanged() {
            if (!Controller.areStandingsValid && Controller.currentView === Controller.View.Standings) {
                Controller.reloadStandings(root.round);
            }
        }

        function onCurrentViewChanged() {
            if (!Controller.areStandingsValid && Controller.currentView === Controller.View.Standings) {
                Controller.reloadStandings(root.round);
            }
        }
    }

    Connections {
        target: Controller.tournament

        function onTiebreaksChanged(): void {
            Controller.areStandingsValid = false;
        }
    }

    Component.onCompleted: Controller.reloadStandings(root.round)

    Components.ConvergentContextMenu {
        id: menu

        Controls.Action {
            icon.name: "documentinfo-symbolic"
            text: KI18n.i18nc("@action:inmenu", "Open Player Details")
            onTriggered: root.openPlayerDetails()
        }
    }

    delegate: TableDelegate {
        id: delegate

        required property int index
        required property bool editing
        required property string displayText

        text: displayText

        contextMenu: menu
    }

    Kirigami.PlaceholderMessage {
        parent: root
        anchors.centerIn: parent
        width: parent.width - Kirigami.Units.gridUnit * 4
        text: KI18n.i18nc("@info:placeholder", "No standings yet")
        visible: Controller.tournament.currentRound < 1
    }
}
