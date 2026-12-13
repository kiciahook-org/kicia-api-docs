---
title: 'Scope'
description: "What a feature gets while it's on."
---
Each time a feature turns on, your `OnEnabled` functions get a new scope. It lasts until the
feature turns off, and everything made through it is cleaned up at that point.

```luau
local script = kicia.Register({ Name = "Scope Demo" })
local feature = script:Feature({ Name = "Scope Demo" })

feature:OnEnabled(function(scope)
    scope:OnFrame("Heartbeat", function(deltaTime)
        -- every frame while the feature is on
    end)

    scope:Connect(script.Events.Died, function()
        script.Ui.Notify("You died")
    end)

    scope:Connect(workspace.ChildAdded, function(child)
        print("added to workspace:", child.Name)
    end)

    scope:Delay(10, function()
        script.Ui.Notify("Scope Demo has been on for 10 seconds")
    end)

    scope:Spawn(function()
        -- cancelled with the scope, so no exit check
        while true do
            print("still on")
            task.wait(5)
        end
    end)

    local part = Instance.new("Part")
    part.Anchored = true
    part.Parent = workspace
    scope:Add(function()
        part:Destroy()
    end)
end)
```

Turn the feature off and the frame callback stops, both events disconnect, the delay and the loop
are cancelled, and the part is destroyed. Turn it on again and `OnEnabled` runs with a fresh scope.
A feature also turns off when its script is destroyed.

Functions you give a scope count as the feature's code, so
[an error in one](/kicia-api-docs/getting-started/#when-your-code-errors) turns the feature off.

## Scope or script

A connection made directly on the script handle doesn't care about the toggle. It keeps running
while the feature is off and ends with the script.

```luau
-- runs even while the feature is off
script.Events.Died:Connect(onDied)

feature:OnEnabled(function(scope)
    -- runs while the feature is on
    scope:Connect(script.Events.Died, onDied)
    scope:Add(script.Hooks.OnBeforeShot(onShot))
end)
```

Use `scope:Connect` for events. Hooks and ESP flags return a connection, so hand that to
`scope:Add`.

## Members

### scope:IsActive

```luau
scope:IsActive() -> boolean
```

Returns `true` while the scope is alive. Don't keep a scope around to poll it later. Once it has
ended, every method on it raises an error, `IsActive` included.

### scope:OnFrame

```luau
scope:OnFrame(phase: FramePhase, callback: (deltaTime: number) -> ())
```

Calls `callback` every frame in `phase`, after KiciaHook's own work for that phase.

| Phase | When |
|---|---|
| `"PreCameraRender"` | Before the camera updates. |
| `"PreRender"` | Before the frame is drawn. |
| `"PreSimulation"` | Before physics runs. |
| `"Heartbeat"` | After physics. |

Any other `phase` raises an error. Frame callbacks must not yield.

### scope:Connect

```luau
scope:Connect(event: Event | RBXScriptSignal, callback: (...any) -> ())
```

Connects `callback` to an API event or any Roblox signal, and disconnects it when the scope ends.
Returns nothing.

### scope:Delay

```luau
scope:Delay(seconds: number, callback: () -> ())
```

Like `task.delay`, but cancelled if the scope ends first.

### scope:Spawn

```luau
scope:Spawn(callback: (...any) -> (), ...: any)
```

Like `task.spawn(callback, ...)`. The thread is cancelled when the scope ends, even in the middle
of a `task.wait`.

### scope:Add

```luau
scope:Add(cleanup: (() -> ()) | Connection)
```

Give it a function and it runs when the scope ends. Give it a connection from the API and it gets
disconnected instead. Cleanups run newest first.

A cleanup function can still use the script handle, even when the scope is ending because the
script itself is being destroyed.

`scope:Add` doesn't take Roblox connections or Instances. Use `scope:Connect` for a Roblox signal
and wrap anything else in a function, like the part in the example above.

## Claims

A scope can take over three parts of your local player's state while the feature is on. Pass `nil`
to release a claim. Whatever is still claimed is released when the scope ends.

### scope:SetServerCFrame

```luau
scope:SetServerCFrame(cframe: CFrame?)
```

Sets the position your character presents to the server. It's applied after each `Heartbeat` while
your character is alive. Dying drops every server position claim, so set it again after you
respawn. Setting it every frame from `OnFrame` takes care of that.

```luau
local lift = feature.Settings:AddSlider({ Label = "Lift", Min = 0, Max = 20, Default = 5, Suffix = " studs" })

feature:OnEnabled(function(scope)
    scope:OnFrame("Heartbeat", function()
        local me = script.Fighters.GetLocal()
        local root = me and me:GetRootPart()
        if root ~= nil then
            scope:SetServerCFrame(root.CFrame + Vector3.new(0, lift:Get(), 0))
        end
    end)
end)
```

[`script.Control.GetServerCFrame()`](/kicia-api-docs/reference/control/) reads the position currently presented.

### scope:SetViewAngles

```luau
scope:SetViewAngles(pitch: number?, yaw: number?)
```

Sets the look angles other players see, in degrees. They're applied after each `Heartbeat`. Pass
both numbers to claim, or call it with no arguments to release.

### scope:SetCameraRotation

```luau
scope:SetCameraRotation(rotation: Vector2?)
```

Sets your own camera's rotation, applied after `PreCameraRender`. `rotation` is
`Vector2.new(pitch, yaw)` in radians, the same form `fighter:GetCameraRotation()` returns.

```luau
feature:OnEnabled(function(scope)
    scope:OnFrame("PreCameraRender", function()
        local me = script.Fighters.GetLocal()
        if me ~= nil then
            local rotation = me:GetCameraRotation()
            -- keep the yaw, level the pitch
            scope:SetCameraRotation(Vector2.new(0, rotation.Y))
        end
    end)
end)
```

### Who wins

The three kinds of claim don't affect each other. When several scopes claim the same thing, the
most recent claim wins. Updating a claim you already hold keeps its place, and releasing it hands
control back to the one before it.

Script claims beat KiciaHook's built-in features, with one exception. Movement Recorder playback
keeps control of the camera.
