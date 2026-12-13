---
title: 'Type definitions'
description: 'Autocomplete and type checking for your editor.'
---
<a href="/kicia-api-docs/assets/kicia.d.luau" download>Download <code>kicia.d.luau</code></a>

`kicia.d.luau` describes the whole API for [luau-lsp](https://github.com/JohnnyMorganz/luau-lsp),
so your editor can autocomplete it and check your calls. It's only for your editor and changes
nothing when the script runs.

## Setting it up

1. Save `kicia.d.luau` next to your scripts.
2. Add it as a definitions file. In VS Code with the Luau Language Server extension, that goes in
   your workspace's `.vscode/settings.json`:

   ```json
   {
       "luau-lsp.platform.type": "roblox",
       "luau-lsp.types.definitionFiles": {
           "@kicia": "kicia.d.luau"
       }
   }
   ```

   Older versions of the extension take a list instead:
   `"luau-lsp.types.definitionFiles": ["kicia.d.luau"]`.

3. Write your script. The file declares the `kicia` global, so there is no line to add and nothing
   to annotate.

   ```luau
   local script = kicia.Register({ Name = "My Script" })
   ```

To check a script from the command line:

```text
luau-lsp analyze --definitions "@kicia=kicia.d.luau" myscript.luau
```

## What's in it

Every type is global once the file is loaded, so you can use them in your own annotations.

```luau
local script = kicia.Register({ Name = "My Script" })

local function getEquippedGun(): Gun?
    local item = script.Items.GetEquipped()
    if item ~= nil and item.Type == "Gun" then
        return item
    end
    return nil
end
```

| Type | For |
|---|---|
| `Kicia` | The `kicia` global. |
| `Script` | The script handle. |
| `Feature`, `Settings`, `Scope` | Features, their settings and their scopes. |
| `Value<T>`, `ReadOnlyValue<T>`, `LabelHandle` | What settings controls return. |
| `Event<T...>`, `Connection` | Events and their connections. |
| `Fighter`, `HitboxName` | Fighter handles. |
| `Item`, `Gun`, `Melee`, `Throwable`, `CustomItem`, `GunInfo`, `Hit` | Item handles. |
| `Shot`, `OutgoingInput`, `IncomingEvent` | Hook arguments. |
| `HitInfo`, `EliminationInfo`, `ShotInfo`, `GameMode`, `RoundStatus` | Event arguments. |
| `NotifyIntent`, `FramePhase` | Everything else. |

An `Item` is one of four kinds. Check `item.Type` to narrow it, as the function above does.

A dropdown's value is a plain `string`. Passing it where a specific set of strings is expected,
such as `Ui.Notify`'s `Intent`, needs a cast like `{ Intent = style:Get() :: any }`.
