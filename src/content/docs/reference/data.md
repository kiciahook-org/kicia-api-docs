---
title: 'script.Data'
sidebar:
  label: Data
  order: 7
---
Read-only facts about the game.

| Function | Returns |
|---|---|
| `script.Data.GetPing() -> number` | Your round-trip ping, in seconds. |
| `script.Data.GetServerTime() -> number` | The server's clock. |
| `script.Data.GetGameMode() -> "Standard" \| "Tower"` | The current game mode. |

`GetServerTime` is the same clock as `workspace:GetServerTimeNow()`.

The game mode is `"Tower"` in Zombie Tower and Gargoyle Tower duels and `"Standard"` everywhere
else.

```luau
local script = kicia.Register({ Name = "Data Demo" })

local pingMs = math.round(script.Data.GetPing() * 1000)
print(`ping: {pingMs} ms, mode: {script.Data.GetGameMode()}`)
```
