// Keybind & gesture cheatsheet  —  run with `qs -c cheatsheet`
// Symlinked to ~/.config/quickshell/cheatsheet by caelestia.nix; toggled by
// kbCheatsheet (hypr-user.lua). The list comes from caelestia/cheatsheet.lua,
// which writes $XDG_RUNTIME_DIR/hypr-cheatsheet.json on every config load;
// colours follow Caelestia's current scheme.
//
// Type to filter · Esc clears the filter, then closes · click outside closes.

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: root

    // ── Data ────────────────────────────────────────────────────────────
    property var sections: []
    property var scheme: ({})
    property string query: ""

    FileView {
        path: Quickshell.env("XDG_RUNTIME_DIR") + "/hypr-cheatsheet.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.sections = JSON.parse(text()).sections || []; }
            catch (e) { console.warn("cheatsheet: bad JSON:", e); }
        }
        onLoadFailed: root.sections = []
    }

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/caelestia/scheme.json"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try { root.scheme = JSON.parse(text()).colours || {}; }
            catch (e) { }
        }
    }

    function col(name, fallback) {
        const v = scheme[name];
        return v ? "#" + v : fallback;
    }

    readonly property color cScrim:     "#000000"
    readonly property color cSurface:   col("surfaceContainer", "#1b1b1f")
    readonly property color cCard:      col("surfaceContainerHighest", "#2a2a30")
    readonly property color cOutline:   col("outlineVariant", "#44464f")
    readonly property color cText:      col("onSurface", "#e4e1e6")
    readonly property color cSubtext:   col("onSurfaceVariant", "#c5c6d0")
    readonly property color cPrimary:   col("primary", "#adc6ff")
    readonly property color cKey:       col("surfaceContainerLow", "#1f1f23")
    readonly property color cOnKey:     col("onSurface", "#e4e1e6")
    readonly property color cChipBorder: col("outline", "#8e9099")
    readonly property color cGesture:   col("primaryContainer", "#2f4578")
    readonly property color cOnGesture: col("onPrimaryContainer", "#d8e2ff")

    readonly property string monoFont: "Hack Nerd Font"

    // ── Filtering & column layout ───────────────────────────────────────
    function itemText(sec, it) {
        let s = sec.title + " " + it.desc;
        if (it.keys) s += " " + it.keys.map(c => c.join(" ")).join(" ");
        if (it.mods) s += " " + it.mods.join(" ") + " " + it.fingers + " finger " + it.motion;
        return s.toLowerCase();
    }

    readonly property var filtered: {
        const words = query.toLowerCase().split(/\s+/).filter(w => w.length);
        const out = [];
        for (const sec of sections) {
            const items = sec.items.filter(it => {
                const t = itemText(sec, it);
                return words.every(w => t.includes(w));
            });
            if (items.length) out.push({ title: sec.title, kind: sec.kind, items: items });
        }
        return out;
    }

    // Masonry: drop each section into the currently shortest column.
    function distribute(secs, n) {
        const cols = [], heights = [];
        for (let i = 0; i < n; i++) { cols.push([]); heights.push(0); }
        for (const s of secs) {
            let best = 0;
            for (let i = 1; i < n; i++) if (heights[i] < heights[best]) best = i;
            cols[best].push(s);
            heights[best] += s.items.length + 2.5;
        }
        return cols;
    }

    // ── Window ──────────────────────────────────────────────────────────
    PanelWindow {
        id: win

        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "cheatsheet"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Dim backdrop; click it to close
        Rectangle {
            id: backdrop
            anchors.fill: parent
            color: root.cScrim
            opacity: 0
            Component.onCompleted: opacity = 0.45
            Behavior on opacity { NumberAnimation { duration: 180 } }
            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        }

        Rectangle {
            id: card
            anchors.centerIn: parent
            width: Math.min(parent.width - 80, 1560)
            height: Math.min(parent.height - 80, header.height + body.contentHeight + 64)
            radius: 24
            color: root.cSurface
            border.color: root.cOutline
            border.width: 1
            clip: true

            opacity: 0
            scale: 0.96
            Component.onCompleted: { opacity = 1; scale = 1; }
            Behavior on opacity { NumberAnimation { duration: 180 } }
            Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

            MouseArea { anchors.fill: parent } // swallow clicks so they don't close

            // Header: title + search
            RowLayout {
                id: header
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: 28 }
                spacing: 16

                Text {
                    text: "Keybinds & gestures"
                    color: root.cText
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                }

                Item { Layout.fillWidth: true }

                TextField {
                    id: search
                    Layout.preferredWidth: 320
                    focus: true
                    placeholderText: "Filter…"
                    placeholderTextColor: root.cSubtext
                    color: root.cText
                    font.pixelSize: 15
                    leftPadding: 16; rightPadding: 16; topPadding: 9; bottomPadding: 9
                    selectionColor: root.cPrimary
                    background: Rectangle {
                        radius: height / 2
                        color: root.cCard
                        border.color: search.activeFocus ? root.cPrimary : root.cOutline
                        border.width: 1
                    }
                    onTextChanged: root.query = text
                    Keys.onEscapePressed: text.length ? text = "" : Qt.quit()
                    Component.onCompleted: forceActiveFocus()
                }

                Text {
                    text: "Esc to close"
                    color: root.cSubtext
                    font.pixelSize: 13
                }
            }

            Flickable {
                id: body
                anchors {
                    top: header.bottom; bottom: parent.bottom; left: parent.left; right: parent.right
                    topMargin: 20; leftMargin: 28; rightMargin: 28; bottomMargin: 28
                }
                contentWidth: width
                contentHeight: columnsRow.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                readonly property int nCols: Math.max(1, Math.min(4, Math.floor(width / 380)))
                readonly property real colWidth: (width - (nCols - 1) * 16) / nCols

                Row {
                    id: columnsRow
                    spacing: 16

                    Repeater {
                        model: root.distribute(root.filtered, body.nCols)

                        Column {
                            required property var modelData
                            width: body.colWidth
                            spacing: 16

                            Repeater {
                                model: parent.modelData
                                delegate: sectionCard
                            }
                        }
                    }
                }

                Text {
                    visible: root.filtered.length === 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    topPadding: 40
                    text: root.sections.length ? "Nothing matches “" + root.query + "”"
                                               : "No cheatsheet data yet — reload Hyprland to generate it"
                    color: root.cSubtext
                    font.pixelSize: 15
                }
            }
        }
    }

    // ── Section card ────────────────────────────────────────────────────
    Component {
        id: sectionCard

        Rectangle {
            id: sec
            required property var modelData
            width: body.colWidth
            height: secCol.implicitHeight + 28
            radius: 16
            color: root.cCard

            Column {
                id: secCol
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
                spacing: 8

                Text {
                    text: sec.modelData.title
                    color: root.cPrimary
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1
                    bottomPadding: 2
                }

                Repeater {
                    model: sec.modelData.items

                    RowLayout {
                        id: row
                        required property var modelData
                        width: secCol.width
                        spacing: 12

                        // Keys / gesture chips: one combo per line, fixed width so
                        // the descriptions line up
                        Column {
                            Layout.preferredWidth: secCol.width * 0.5
                            Layout.alignment: Qt.AlignTop
                            spacing: 4

                            Repeater {
                                model: row.modelData.keys ?? []
                                Flow {
                                    id: comboRow
                                    required property var modelData
                                    width: parent.width
                                    spacing: 3
                                    Repeater {
                                        model: comboRow.modelData
                                        Chip { required property var modelData; label: modelData }
                                    }
                                }
                            }

                            // Gesture: modifier chips + a "N-finger motion" chip
                            Flow {
                                visible: row.modelData.fingers !== undefined
                                width: parent.width
                                spacing: 3
                                Repeater {
                                    model: row.modelData.mods ?? []
                                    Chip { required property var modelData; label: modelData }
                                }
                                Chip {
                                    gesture: true
                                    label: row.modelData.fingers + "-finger " + row.modelData.motion
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            topPadding: 3
                            text: row.modelData.desc
                            color: root.cText
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }
        }
    }

    component Chip: Rectangle {
        property string label
        property bool gesture: false
        width: chipText.implicitWidth + 12
        height: chipText.implicitHeight + 6
        radius: 6
        color: gesture ? root.cGesture : root.cKey
        border.width: 1
        border.color: gesture ? root.cPrimary : root.cChipBorder

        Text {
            id: chipText
            anchors.centerIn: parent
            text: parent.label
            color: parent.gesture ? root.cOnGesture : root.cOnKey
            font.family: root.monoFont
            font.pixelSize: 12
        }
    }
}
