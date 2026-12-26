// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2025 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.chessament

Controls.ItemDelegate {
    id: delegate

    required property ListView listView
    required property int count
    required property TiebreakModel tiebreakModel

    required property int index

    required property string name
    required property bool isConfigurable
    required property var options

    text: name

    highlighted: false
    hoverEnabled: false
    down: false

    width: listView?.width

    contentItem: FocusScope {
        implicitHeight: layout.height

        RowLayout {
            id: layout

            anchors {
                left: parent.left
                right: parent.right
            }
            height: Math.max(implicitHeight, dragHandle.visible ? dragHandle.implicitHeight : 0)
            spacing: Kirigami.Units.smallSpacing

            Kirigami.ListItemDragHandle {
                id: dragHandle

                listItem: delegate
                listView: delegate.listView
                onMoveRequested: function (oldIndex: int, newIndex: int): void {
                    delegate.tiebreakModel.move(oldIndex, newIndex);
                }
            }

            Controls.Label {
                text: delegate.text
                elide: Text.ElideRight

                Layout.fillWidth: true
            }

            Controls.Button {
                text: KI18n.i18nc("@action:button", "Configure tiebreak")
                icon.name: "settings-configure-symbolic"
                flat: true
                enabled: delegate.isConfigurable
                display: Controls.Button.IconOnly
                Controls.ToolTip.text: KI18n.i18nc("@action:button", "Configure tiebreak")
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.delay: Kirigami.Units.toolTipDelay
                onPressed: {
                    const dialog = Qt.createComponent("org.kde.chessament", "TiebreakDialog").createObject(delegate, {
                        "options": delegate.options,
                        "parent": delegate.Controls.Overlay.overlay
                    });
                    dialog.accepted.connect(() => {
                        delegate.options = dialog.options;
                    });
                    dialog.open();
                }
            }

            Controls.Button {
                text: KI18n.i18nc("@action:button", "Delete Tiebreak")
                icon.name: "list-remove-symbolic"
                flat: true
                enabled: delegate.count > 1
                display: Controls.Button.IconOnly
                Controls.ToolTip.text: KI18n.i18nc("@action:button", "Delete tiebreak")
                Controls.ToolTip.visible: hovered
                Controls.ToolTip.delay: Kirigami.Units.toolTipDelay
                onPressed: delegate.tiebreakModel.remove(delegate.index)
            }
        }
    }
}
