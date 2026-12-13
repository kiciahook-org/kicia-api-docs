---
title: 'script.Items'
sidebar:
  label: Items
  order: 2
---
Your own items, as item handles.

## Functions

| Function | Returns |
|---|---|
| `script.Items.GetEquipped() -> Item?` | The item you're holding. |
| `script.Items.GetAll() -> { Item }` | Every item in your inventory. |
| `script.Items.FindByName(name: string) -> Item?` | One of your items, by name. |
| `script.Items.PickLoadoutAsync(names: { string }) -> boolean` | Picks your loadout. Yields. |

### PickLoadoutAsync

```luau
script.Items.PickLoadoutAsync(names: { string }) -> boolean
```

Picks your loadout. `names[1]` goes in slot 1, `names[2]` in slot 2, and so on. Returns `true` if
the loadout was picked, and `false` if it failed or picking isn't possible right now.

It yields until the pick is done. Call it from `scope:Spawn` or a thread of your own, never from a
frame callback or a hook.

```luau
local script = kicia.Register({ Name = "Loadout" })
local feature = script:Feature({ Name = "Pick Loadout" })

feature:OnEnabled(function(scope)
    scope:Spawn(function()
        local isPicked = script.Items.PickLoadoutAsync({ "Assault Rifle", "Handgun", "Katana", "Grenade" })
        print("picked:", isPicked)
    end)
end)
```

## Item handles

An item keeps the same handle while it's in your inventory. Once the item is gone, the handle
stops working.

Every item has these.

| Member | Description |
|---|---|
| `item.Name` | The item's name. |
| `item.Type` | `"Gun"`, `"Melee"`, `"Throwable"` or `"Custom"`. |
| `item:Equip()` | Equips the item. |
| `item:IsEquipped() -> boolean` | Whether you're holding it. |

The rest depend on `item.Type`, so check it first.

```luau
local script = kicia.Register({ Name = "Ammo Readout" })

local item = script.Items.GetEquipped()
if item ~= nil and item.Type == "Gun" then
    print(item:GetAmmo(), "/", item.Info.MaxAmmo)
end
```

### Aiming arguments

`ShootAt`, `Attack` and `HeavyAttack` take the same three arguments.

| Argument | Type | |
|---|---|---|
| `origin` | `CFrame` | Where the attack comes from. |
| `direction` | `CFrame` | The direction it travels in. |
| `hit` | `Hit?` | What it hits. Optional. |

`Hit` is `{ Part: BasePart, Offset: Vector3? }`, where `Offset` is the hit point in `Part`'s
object space.

### Gun

| Member | Description |
|---|---|
| `gun.Info` | Read-only weapon facts. |
| `gun:ShootAt(origin: CFrame, direction: CFrame, hit: Hit?)` | Fires the gun. |
| `gun:Reload() -> boolean` | Starts a reload. |
| `gun:GetAmmo() -> number` | Rounds in the magazine. |
| `gun:GetAmmoReserve() -> number` | Rounds in reserve. |
| `gun:IsReloading() -> boolean` | |
| `gun:IsOnShootCooldown() -> boolean` | |
| `gun:GetShootTimeRemaining() -> number` | Seconds until it can shoot again. |

`Reload` returns `false` and does nothing if the gun is already reloading, has a full magazine or
has no reserve ammo.

`GetAmmoReserve` returns `math.huge` when the reserve is unlimited, and `0` for guns that can't
reload.

Any field of `gun.Info` can be `nil` for a given weapon.

| Field | Type |
|---|---|
| `IsRaycast`, `IsProjectile` | `boolean` |
| `ProjectileSpeed`, `ProjectileGravity`, `ProjectileLifetime` | `number` |
| `ShootCooldown`, `ShootDamage`, `ShootSpread`, `ShootPellets`, `BurstCount` | `number` |
| `MaxAmmo` | `number` |
| `DamageType` | `"Bullet"`, `"Projectile"` or `"Splash"` |

### Melee

| Member | Description |
|---|---|
| `melee:Attack(origin: CFrame, direction: CFrame, hit: Hit?)` | A normal attack. |
| `melee:HeavyAttack(origin: CFrame, direction: CFrame, hit: Hit?)` | A heavy attack. |
| `melee:Dash()` | Tries to dash. |
| `melee:IsOnDashCooldown() -> boolean` | |

The game applies the dash cooldown itself.

### Throwable

| Member | Description |
|---|---|
| `throwable:WindUp() -> boolean` | Winds up a throw. |
| `throwable:ThrowAt(cameraCFrame: CFrame, detonateDelay: number?) -> boolean` | Releases the throw. |
| `throwable:IsOnCooldown() -> boolean` | |

`WindUp` starts a throw if one isn't already being held. It returns `true` once the wind-up has
finished and `ThrowAt` can release it, so keep calling it until it does.

`ThrowAt` releases a wound-up throw from `cameraCFrame`, along its look direction, and returns
whether it was thrown. The throwable detonates `detonateDelay` seconds after the throw. Leave that
out and it uses the item's own fuse.

### Custom

Every other item.

| Member | Description |
|---|---|
| `custom:Reload()` | Starts a reload, if the item has one. Returns nothing. |
| `custom:GetAmmo() -> number?` | Ammo, or `nil` if the item doesn't use any. |
| `custom:GetAmmoReserve() -> number?` | Reserve ammo, or `nil`. |
| `custom:IsReloading() -> boolean` | |
