---
title: 'Getting started'
description: 'Where script files go, your first script, and how to run it.'
---
## Where script files go

Scripts live in this folder, inside your executor's workspace folder:

```text
kiciahook/rivals_v3/scripts/
```

KiciaHook creates it the first time it loads. Every `.lua` and `.luau` file in there shows up in
the menu under **Scripts → Manager**.

## Your first script

Create `hello.luau` in that folder:

```luau
local script = kicia.Register({ Name = "Hello" })
local feature = script:Feature({ Name = "Hello" })
local message = feature.Settings:AddTextBox({ Label = "Message", Default = "Hello from my first script!" })

feature:OnEnabled(function(scope)
    script.Ui.Notify(message:Get(), { Intent = "success" })

    scope:Add(function()
        script.Ui.Notify("Hello turned off")
    end)
end)
```

`kicia` is a global that KiciaHook gives every script file. You don't have to fetch it or wait for
it. It has one function, `kicia.Register`, which names your script and returns the script handle.
Everything else in the API is on that handle.

`script:Feature` adds a **Hello** section to **Scripts → Features** with an **Enabled** toggle, and
`AddTextBox` puts a text box under it. The function you give `OnEnabled` runs each time the feature
turns on. Its `scope` lasts until the feature turns off, and that's when the function passed to
`scope:Add` runs. [Features & Settings](/kicia-api-docs/features-and-settings/) and [Scope](/kicia-api-docs/scope/) cover both
in full.

## Running scripts

Open **Scripts → Manager**. Each file has a row with these buttons:

| Button | What it does |
|---|---|
| Power | Runs the file, or unloads it if it's running. |
| Arrows | Reloads a running file. |
| Pin | Runs the file every time KiciaHook loads. |

A lit dot marks a running file. A warning mark shows up when the file failed to load or something
in it errored. Hover the name, or long-press it on a touch screen, to read the first line of the
error. The full error is in the console.

If you add or delete files while KiciaHook is running, press **Refresh List**. A running file you
deleted is unloaded at that point.

Pins are saved in your config profile. After a server hop, pinned files run again once KiciaHook
itself has loaded again. For that you need **Settings → General → Startup → Re-run After Teleport**
or your executor's auto-execute.

## Unloading

**Unload** destroys every script the file registered and stops the file's own thread, so a `while`
loop at the top of the file ends too. **Reload** does that and then runs the file again. What a
script takes with it when it's destroyed is listed under
[`kicia.Register`](/kicia-api-docs/features-and-settings/#kiciaregister).

:::caution
Unloading can't stop what you made outside the API. A thread from `task.spawn` or `task.delay`, a
plain Roblox connection, an Instance or a drawing all stay behind. Make those inside a feature and
tie them to its [scope](/kicia-api-docs/scope/), which cleans them up when the feature turns off.
:::

A handler that was sitting in a `task.wait` when its script ended still wakes up afterwards. Its
next call on the script handle raises an error, and so does the file's `kicia.Register` once the
file is unloaded.

When KiciaHook itself unloads, every script ends with it.

## Sharing between files

A file's globals are private to that file. A name you assign without `local` can't be seen from
another file. To share a value, put it in `getgenv()`:

```luau
getgenv().sharedValue = 5
```

Code you load with your own `loadstring` doesn't get the file's `kicia`, so anything it registers
won't unload with the file. Pass it your `script` handle instead.

## Running from the executor

A script also runs if you execute it straight from your executor, because there is a global
`kicia` as well. That isn't supported. Without a file there is no row in the Manager, so nothing
in the menu unloads the script. It stays until it calls `script:Destroy()`, its name is registered
again, or KiciaHook unloads.

## When your code errors

Your functions run protected, so an error can't break KiciaHook or the game. The error is printed
to the console and you get a notification. What happens next depends on where the code was running.

| Where | What happens |
|---|---|
| A feature's code | The feature turns itself off. |
| A handler connected on the script | That one call is skipped. |
| An ESP flag function | The flag is removed. |
| The top of the file | The rest of the file doesn't run. |

A feature's code is its `OnEnabled` functions, anything run through its scope, a setting's
`OnChanged` and a button's `OnClick`. Hooks count as handlers on the script. So do events you
connect with `event:Connect` instead of `scope:Connect`.
