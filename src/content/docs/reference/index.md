---
title: 'API reference'
sidebar:
  label: Overview
  order: 0
---
Everything here lives on the script handle that `kicia.Register` returns. These pages call it
`script`.

```luau
local script = kicia.Register({ Name = "My Script" })
```

| Namespace | What's in it |
|---|---|
| [`script.Fighters`](/kicia-api-docs/reference/fighters/) | You and the other players. |
| [`script.Items`](/kicia-api-docs/reference/items/) | Your items, and using them. |
| [`script.Control`](/kicia-api-docs/reference/control/) | One-off actions for your character. |
| [`script.Hooks`](/kicia-api-docs/reference/hooks/) | Change or block shots, input and game events. |
| [`script.Events`](/kicia-api-docs/reference/events/) | Things that happen to you and your match. |
| [`script.World`](/kicia-api-docs/reference/world/) | Raycast and overlap filters for the map. |
| [`script.Data`](/kicia-api-docs/reference/data/) | Item info, ping, server time, game mode. |
| [`script.Ui`](/kicia-api-docs/reference/ui/) | Notifications. |
| [`script.Esp`](/kicia-api-docs/reference/esp/) | Extra text on the player ESP. |

## Events and connections

An event has one method.

```luau
event:Connect(callback: (...) -> ()) -> Connection
```

`Connect` returns a connection. So do the `script.Hooks` functions, `script.Esp.AddFlag` and a
setting's `OnChanged`. A connection has one method too.

```luau
connection:Disconnect()
```

A connection made on a namespace lasts until you disconnect it or its script is destroyed. A
feature turning off doesn't end it. Inside a feature, use `scope:Connect(event, callback)` or
`scope:Add(connection)` and it ends with the feature. [Scope](/kicia-api-docs/scope/) has the details.
