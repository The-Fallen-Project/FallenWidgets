# FallenWidgets

A modular Qt Quick (QML) desktop widget collection for Hyprland. Each widget
composes a reusable panel (`BaseWidget`) and the widgets are shared between two
runners:

- **Quickshell (recommended):** mounts the widgets on Hyprland's `bottom`
  layer-shell layer — above the wallpaper, *below normal windows*, on all
  workspaces, no screen space reserved, no keyboard focus.
- **Qt5 standalone preview:** a plain QML window (`./build/fallenwidgets`)
  useful for quickly previewing a widget.

## Requirements

- Quickshell (`qs`) — for the bottom-layer desktop mode
- Qt 5.15 + CMake 3.16+ — only for the standalone preview build
- Hyprland (tested on 0.57)

## Run on the desktop (Quickshell, bottom layer)

```bash
qs -p ~/Development/FallenWidgets
```

`shell.qml` at the project root is the Quickshell config. It creates a
`PanelWindow` with:

```qml
WlrLayershell.layer: WlrLayer.Bottom          // layer level 1
WlrLayershell.namespace: "fallenwidgets"
WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
exclusionMode: ExclusionMode.Ignore            // no screen-space reservation
anchors { bottom: true; right: true }
margins { bottom: 40; right: 40 }
```

Hyprland layer order on this setup (see `hyprctl layers`):

| Level | Name       | Contents                           |
|-------|------------|------------------------------------|
| 0     | background | wallpaper (hyprpaper)              |
| 1     | bottom     | **FallenWidgets**                  |
| —     | normal     | tiled/floating windows             |
| 2     | top        | waybar / quickshell panels         |
| 3     | overlay    | overlays                           |

Because the widget is a layer-shell surface on level 1, it needs **no window
rules** and stays behind regular windows automatically. To autostart it, add
`"qs -p ~/Development/FallenWidgets"` to the `hl.on("hyprland.start", ...)`
commands list in `~/.config/hypr/hyprland.lua`.

## Standalone preview (optional, Qt5)

```bash
cd ~/Development/FallenWidgets
cmake -S . -B build
cmake --build build
./build/fallenwidgets
```

On Wayland, Qt window flags (`Qt.Tool`, stays-on-bottom, etc.) do **not**
prevent Hyprland from tiling this window. The rule below is persisted in
`~/.config/hypr/hyprland.lua` so the preview floats bottom-right:

```lua
rule({ class = "^(fallenwidgets)$" }, {
    float = true,
    no_focus = true,
    border_size = 0,
    rounding = 0,
    move = "monitor_w-window_w-40 monitor_h-window_h-40",
})
```

Note: a normal window cannot go *below* tiled windows in Hyprland (floating
windows always render above tiled ones, and `alter_zorder` only reorders
floating windows among themselves). Use the Quickshell mode for the bottom
layer.

## Structure

```
FallenWidgets/
├── shell.qml                  # Quickshell entry: PanelWindow on Bottom layer
├── CMakeLists.txt             # Qt5 standalone preview build
├── main.cpp                   # preview bootstrap
├── qml.qrc                    # embeds qml/ into the preview binary
└── qml/
    ├── Main.qml               # preview window + widget canvas
    └── widgets/
        ├── qmldir             # module: FallenWidgets (BaseWidget, TaskWidget, TaskStyle, DateStyle)
        ├── BaseWidget.qml     # reusable panel chrome + `content` area (showHeader toggle)
        ├── TaskWidget.qml     # host panel: switches between TaskStyle / DateStyle
        ├── TaskStyle.qml      # task view: weekday + big date + task list
        └── DateStyle.qml      # date view: month title + white calendar sheet
```

## Widgets

- **TaskWidget** — the custom two-style day widget, `150×156`, 40px from the
  bottom/right screen edges on the bottom layer. The top-right button toggles
  between:
  - **Task style** (default) — coral weekday ("Friday"), dominant day number,
    and a left-aligned task list with checkboxes. The selected task has a subtle
    highlight; clicking a task toggles it done. Completed tasks are muted and
    struck through. Sample tasks live in the `taskModel` `ListModel` inside
    `TaskStyle.qml`.
  - **Date style** — taupe panel with the month title at the top, a white rounded
    calendar sheet, Monday-first grid, Sunday column in red, today softly
    highlighted. Button switches to a list icon to return.

  `TaskWidget` owns the panel chrome (background, border/radius) and switches
  its palette per style; `TaskStyle` and `DateStyle` only render content. The
  weekday/date come from `currentDate: new Date()`.

## Adding a widget

1. Create `qml/widgets/MyWidget.qml` with `BaseWidget` as the root:

```qml
import QtQuick 2.15

BaseWidget {
    title: "My Widget"
    implicitWidth: 220
    implicitHeight: 120

    Item {
        anchors.fill: root.content
        // your UI here
    }
}
```

2. Register it in `qml/widgets/qmldir`:

```
MyWidget 1.0 MyWidget.qml
```

3. Add the file to `qml.qrc` and `CMakeLists.txt` sources.
4. Place it in `shell.qml` (or `qml/Main.qml` for the preview):

```qml
MyWidget { x: 40; y: 40 }
```

## Notes

- A `qmldir` directory import (`import "widgets"` / `import "qml/widgets"`)
  plus `engine.addImportPath("qrc:/qml")` in `main.cpp` makes the widgets
  available to both runners.
- QML array properties use `property var` (QML has no `string[]` type).
- Widgets size themselves with `implicitWidth` / `implicitHeight`.
- Delegate day-cell properties (`today`, `valid`, `dayNumber`) are referenced
  unqualified inside the delegate (not `root.*`).
- `hyprctl keyword` is not supported in this Hyprland build; use
  `hyprctl eval` for one-off Lua rules or edit the config and
  `hyprctl reload`.
- `hyprctl layers` shows the `fallenwidgets` surface under
  `Layer level 1 (bottom)`.
