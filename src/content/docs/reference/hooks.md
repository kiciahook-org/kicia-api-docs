---
title: 'script.Hooks'
sidebar:
  label: Hooks
  order: 4
---
A hook runs your function right before something happens, and lets you change it or block it.
There are hooks for your own shots, for the item input you send and for the events the game
receives.

Each hook function returns a connection. Disconnecting it removes the hook. Inside a feature, pass
the connection to `scope:Add` and the hook is removed when the feature turns off.

A hook that errors is skipped for that call.

:::caution
Hook callbacks run inside the game's own call, so they must not yield. No `task.wait`, no
`...Async` calls.
:::

## OnBeforeShot

```luau
script.Hooks.OnBeforeShot(callback: (shot: Shot) -> (Shot | false)?) -> Connection
```

Runs before each of your shots is sent, after KiciaHook's own aim features have adjusted it.
`shot` has these fields.

| Field | Type | Description |
|---|---|---|
| `Item` | `Item?` | The [item](/kicia-api-docs/reference/items/) that fired, when known. |
| `Kind` | `"StartShooting" \| "StartAiming" \| "FinishAiming"` | The input that fired it. |
| `Origin` | `CFrame` | Where the shot starts. |
| `Direction` | `CFrame` | Where it's going. |
| `HitPart` | `BasePart?` | The part it hits, if any. |
| `HitOffset` | `Vector3?` | The hit point in `HitPart`'s object space. Never `Vector3.zero`. |

Most guns shoot on `StartShooting`. Some items fire on the aiming inputs.

What you return decides what happens to the shot.

| Return | Result |
|---|---|
| `nil` or nothing | The shot goes out, with any changes you made to `shot`. |
| a table | Its `Origin`, `Direction`, `HitPart` and `HitOffset` replace the shot's. |
| `false` | The shot is cancelled and later hooks don't run. |

With several hooks connected, they run in the order they were connected and each one sees the
changes made before it.

A returned table that isn't a valid shot is ignored, for example one whose `Origin` isn't a
`CFrame` or whose `HitOffset` is `Vector3.zero`. If your changes to `shot` leave it invalid, the
original shot is sent unchanged. Both report an error.

To hit a part without choosing a point on it, leave `HitOffset` as `nil` and KiciaHook picks one.

```luau
local script = kicia.Register({ Name = "Shot Guard" })
local feature = script:Feature({ Name = "Shot Guard" })
local hold = feature.Settings:AddKeybind({ Label = "Hold To Block", Mode = "Hold" })

feature:OnEnabled(function(scope)
    scope:Add(script.Hooks.OnBeforeShot(function(shot)
        if hold:Get() then
            return false
        end
        return nil
    end))
end)
```

## OnOutgoingInput

```luau
script.Hooks.OnOutgoingInput(callback: (input: OutgoingInput) -> boolean?) -> Connection
```

Runs for every item input you send to the server. Return `true` to block the input. Anything else
lets it through. `input` has these fields.

| Field | Type | Description |
|---|---|---|
| `ObjectId` | `string` | The id of the item the input is for. |
| `Type` | `string` | The input's name, such as `"StartShooting"`. |
| `Args` | `any` | The game's own arguments, as it sends them. |

```luau
scope:Add(script.Hooks.OnOutgoingInput(function(input)
    print("sending", input.Type)
    return nil
end))
```

## OnIncoming

```luau
script.Hooks.OnIncoming(eventNames: { string }, callback: (event: IncomingEvent) -> boolean?) -> Connection
```

Runs when the game receives one of the named events from the server. `eventNames` must be a
non-empty list of the game's own event names.

Return `true` to block the event, and the game never sees it. Anything else lets it through.
`event` has these fields.

| Field | Type | Description |
|---|---|---|
| `Name` | `string` | Which of your `eventNames` arrived. |
| `ObjectId` | `string` | The id of the object the event is about. |
| `Args` | `any` | The game's own arguments. |
