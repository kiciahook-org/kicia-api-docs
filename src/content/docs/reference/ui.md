---
title: 'script.Ui'
sidebar:
  label: Ui
  order: 8
---
## Notify

```luau
script.Ui.Notify(text: string, options: { Intent: NotifyIntent?, Lifetime: number? }?)
```

Shows a notification in KiciaHook's own notification stack. You can leave out `options`, or
either field in it.

| Option | Type | Description |
|---|---|---|
| `Intent` | `"info" \| "success" \| "warning" \| "error"` | The notification's style. |
| `Lifetime` | `number` | Seconds it stays on screen. |

Any other `Intent` raises an error.

```luau
local script = kicia.Register({ Name = "Notify Demo" })

script.Ui.Notify("Script loaded")
script.Ui.Notify("Out of ammo", { Intent = "warning", Lifetime = 2 })
```
