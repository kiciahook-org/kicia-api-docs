---
title: 'Features & Settings'
description: 'Menu features and the controls you can put in them.'
---
## kicia.Register

```luau
kicia.Register(options: { Name: string }) -> Script
```

Registers a script and returns its handle. `Name` can't be empty, and `script.Name` reads it back.

The script owns everything made through its handle. That's its features, plus every connection
made on its namespaces, such as `script.Events.Died:Connect(...)`, a hook or an ESP flag. Things
made later, inside a callback or after a wait, are owned the same way.

Registering a name that's already taken destroys the old script first. Running a script twice
never leaves two copies of its hooks behind.

The namespaces (`script.Fighters`, `script.Events` and the rest) are in the
[API reference](/kicia-api-docs/reference/).

### script:Destroy

```luau
script:Destroy()
```

Ends the script. Its features leave the menu and every connection it owns is disconnected. After
that the script handle stops working, along with every feature, setting and scope that came from
it. Saved settings stay in your profile, so the next run picks them up.

`Destroy` only ends this one script. The file's other scripts and its top-level thread carry on,
which is where it differs from **Unload** in the [Manager](/kicia-api-docs/getting-started/#unloading).

## script:Feature

```luau
script:Feature(options: { Name: string, Keybind: boolean? }) -> Feature
```

Adds a section called `Name` to **Scripts → Features**, starting with an **Enabled** toggle. The
name can't be empty and must be unique within the script. Sections alternate between the page's
two columns in the order you create them.

Pass `Keybind = true` to give the toggle a keybind. Its modes are **Always** (the default, where
the feature follows the toggle), **Toggle** and **Hold**, and the feature shows in the keybind
list.

The toggle, the keybind and every setting are saved with your profile, under the script name and
feature name. Rename the script, the feature or a setting's `Label` and that part starts from its
defaults again.

```luau
local script = kicia.Register({ Name = "My Script" })
local feature = script:Feature({ Name = "Speed Readout", Keybind = true })

feature:OnEnabled(function(scope)
    scope:OnFrame("Heartbeat", function()
        local me = script.Fighters.GetLocal()
        if me ~= nil then
            print(me:GetVelocity().Magnitude)
        end
    end)
end)
```

| Member | Description |
|---|---|
| `feature.Name` | The feature's name. |
| `feature.Settings` | Adds controls. See [Settings](#settings). |
| `feature:OnEnabled(callback)` | Runs `callback(scope)` when the feature turns on. |
| `feature:IsEnabled()` | `true` while the feature is on. |

`OnEnabled` hands your function a new [scope](/kicia-api-docs/scope/) every time the feature turns on. If the
feature is already on when you call it, your function runs right away. You can add several, and
they run in the order you added them.

## Settings

`feature.Settings` adds controls under the Enabled toggle, in the order you add them.

```luau
local size = feature.Settings:AddSlider({ Label = "Size", Min = 1, Max = 10, Default = 4 })

print(size:Get()) --> 4
size:Set(6)
size:OnChanged(function(newSize)
    print("size is now", newSize)
end)
```

Every control needs a `Label`. It's the text in the menu and also the key the value is saved
under, so it can't be empty and must be unique within the feature. `Tooltip` is optional hover
text.

Most controls return a value handle:

| Method | Description |
|---|---|
| `value:Get()` | The current value. |
| `value:Set(newValue)` | Changes the value and saves it. |
| `value:OnChanged(callback)` | Calls `callback(newValue)` on every change. |

`Set` acts as if the user had changed the control in the menu. A value of the wrong type or
outside the allowed range raises an error. `OnChanged` fires for changes from the menu and from
`Set`, and returns a connection with `:Disconnect()`.

`OnChanged` and `OnClick` functions run whether the feature is on or off, until the script is
destroyed. Pass the connection to `scope:Add` if it should only run while the feature is on.

### Controls

| Control | Options | Value |
|---|---|---|
| `AddToggle` | `Default?` | `boolean` |
| `AddSlider` | `Min`, `Max`, `Step?`, `Suffix?`, `Default?` | `number` |
| `AddDropdown` | `Options`, `Default?` | `string` |
| `AddMultiDropdown` | `Options`, `Default?` | `{ string }` |
| `AddColor` | `Default?` | `Color3` |
| `AddTextBox` | `Placeholder?`, `Default?` | `string` |
| `AddKeybind` | `Mode?` | `boolean`, read-only |
| `AddButton` | `OnClick` | none |
| `AddLabel` | none | a label handle |

Options with a `?` are optional.

#### AddToggle

Off unless you pass `Default = true`.

```luau
local showFlag = feature.Settings:AddToggle({ Label = "Show Flag", Default = true })
```

#### AddSlider

`Min` must be less than `Max`. `Default` falls back to `Min` and is clamped into the range.
`Suffix` is shown after the number. `Step` only affects the slider in the menu, so `Set` takes any
number from `Min` to `Max`.

```luau
local range = feature.Settings:AddSlider({
    Label = "Range",
    Min = 25,
    Max = 500,
    Step = 25,
    Default = 200,
    Suffix = " studs",
})
```

#### AddDropdown

`Options` is a non-empty list of strings. `Default` has to be one of them, and so does anything
you `Set`. Without a `Default` the first option is picked.

```luau
local mode = feature.Settings:AddDropdown({ Label = "Mode", Options = { "Nearest", "Lowest HP" } })
print(mode:Get()) --> "Nearest"
```

#### AddMultiDropdown

Lets the user pick any number of options, none by default. `Get` returns the picked ones as a new
list in alphabetical order. `Set` takes a list of options.

```luau
local logged = feature.Settings:AddMultiDropdown({
    Label = "Log",
    Options = { "Hits", "Eliminations", "Damage" },
    Default = { "Eliminations" },
})

local function isLogging(name: string): boolean
    return table.find(logged:Get(), name) ~= nil
end
```

#### AddColor

White unless you pass a `Default`.

```luau
local color = feature.Settings:AddColor({ Label = "Flag Color", Default = Color3.fromRGB(255, 200, 0) })
```

#### AddTextBox

Empty unless you pass a `Default`.

```luau
local greeting = feature.Settings:AddTextBox({ Label = "Greeting", Placeholder = "Say something" })
```

#### AddKeybind

A key the user binds in the menu. `Mode` is `"Hold"` or `"Toggle"` and sets the mode the bind
starts in, `"Hold"` if you leave it out. The user can switch modes in the menu.

`Get` is `true` while the key is held in Hold mode, or once it has been toggled on in Toggle mode.
There is no `Set`, because only the key changes it.

```luau
local boost = feature.Settings:AddKeybind({ Label = "Boost", Mode = "Hold" })

boost:OnChanged(function(isActive)
    print("boost", isActive)
end)
```

#### AddButton

Calls `OnClick` when pressed. Returns nothing.

```luau
feature.Settings:AddButton({
    Label = "Say Hi",
    OnClick = function()
        script.Ui.Notify("Hi!")
    end,
})
```

#### AddLabel

A line of text. It shows `Label` until you call `SetText`, and `Label` stays the control's key
either way.

```luau
local status = feature.Settings:AddLabel({ Label = "Status" })
status:SetText("Off")
```
