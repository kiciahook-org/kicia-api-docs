---
title: 'script.Events'
sidebar:
  label: Events
  order: 5
---
Things that happen to you and in your match. Connect with `event:Connect(callback)`. Inside a
feature, use `scope:Connect(event, callback)` and the connection ends with the feature.

| Event | Arguments | Fires when |
|---|---|---|
| `Spawned` | none | Your character spawns. |
| `Died` | none | Your character dies. |
| `DamageTaken` | `(amount: number, health: number)` | Your health drops. |
| `HitLanded` | `(hit: HitInfo)` | The server reports a hit you landed. |
| `Eliminated` | `(elimination: EliminationInfo)` | The server reports a player you eliminated. |
| `ShotFired` | `(shot: ShotInfo)` | The server reports where one of your shots landed. |
| `GameModeChanged` | `(mode: "Standard" \| "Tower")` | The game mode changes. |
| `RoundStatusChanged` | `(status: RoundStatus)` | Your duel's round status changes. |
| `MapChanged` | `(mapName: string?)` | A map loads or is removed. |

`DamageTaken` gives you the health you lost, then the health you have left. `mapName` is `nil`
when the map was removed.

The game modes are the ones [`script.Data.GetGameMode()`](/kicia-api-docs/reference/data/) returns.

`RoundStatus` is one of `"RoundStarting"`, `"RoundStarted"`, `"RoundFinished"` or `"GameOver"`.

```luau
local script = kicia.Register({ Name = "Kill Notifier" })
local feature = script:Feature({ Name = "Kill Notifier" })

feature:OnEnabled(function(scope)
    scope:Connect(script.Events.Eliminated, function(elimination)
        local name = if elimination.Player then elimination.Player.Name else elimination.Character.Name
        script.Ui.Notify(`Eliminated {name}`, { Intent = "success", Lifetime = 3 })
    end)

    scope:Connect(script.Events.RoundStatusChanged, function(status)
        if status == "RoundStarting" then
            script.Ui.Notify("New round")
        end
    end)
end)
```

## Tables

Handlers get new tables, so you're free to keep them.

### HitInfo

| Field | Type | |
|---|---|---|
| `Player` | `Player?` | `nil` if the character isn't a player's. |
| `Character` | `Model` | |
| `Part` | `BasePart` | The part that was hit. |
| `Damage` | `number` | |
| `IsHeadshot` | `boolean` | |

### EliminationInfo

| Field | Type |
|---|---|
| `Player` | `Player?` |
| `Character` | `Model` |

### ShotInfo

| Field | Type | |
|---|---|---|
| `Item` | `Item` | The [item](/kicia-api-docs/reference/items/) that fired. |
| `HitPositions` | `{ Vector3 }` | Where each bullet landed. |
