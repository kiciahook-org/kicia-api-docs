---
title: 'script.Fighters'
sidebar:
  label: Fighters
  order: 1
---
You and the other players in your game, as fighter handles.

## Functions

| Function | Returns |
|---|---|
| `script.Fighters.GetLocal() -> Fighter?` | Your own fighter. |
| `script.Fighters.GetAll() -> { Fighter }` | Every other player's fighter. |
| `script.Fighters.GetEnemies() -> { Fighter }` | The other fighters that are your enemies. |
| `script.Fighters.GetByPlayer(player: Player) -> Fighter?` | Another player's fighter, or `nil`. |

`GetLocal` returns `nil` if your fighter doesn't exist yet. The other three never return your own
fighter.

```luau
local script = kicia.Register({ Name = "Enemy List" })

for _, enemy in script.Fighters.GetEnemies() do
    local health, maxHealth = enemy:GetHealth()
    print(enemy.Player.Name, health, maxHealth, enemy:GetEquippedItemName())
end
```

## Events

| Event | Arguments | Fires when |
|---|---|---|
| `script.Fighters.Added` | `(fighter: Fighter)` | Another player's fighter appears. |
| `script.Fighters.Removed` | `(fighter: Fighter)` | Another player's fighter is gone. |

Neither fires for your own fighter. By the time `Removed` fires the handle may have stopped
working, so read `fighter.Player` and don't call its methods.

## Fighter handles

A fighter keeps the same handle for as long as it exists, so you can use it as a table key. Once
the player has left, the handle stops working.

A fighter stays around between lives. While it's dead, `IsAlive()` is `false`, the part getters
return `nil`, `GetHealth()` returns `0, 0` and `GetVelocity()` returns `Vector3.zero`.

| Member | Description |
|---|---|
| `fighter.Player` | The fighter's `Player`. |
| `fighter.IsLocal` | `true` for your own fighter. |
| `fighter:IsEnemy() -> boolean` | Always `false` for you. |
| `fighter:IsAlive() -> boolean` | Whether it has a living character right now. |
| `fighter:GetHealth() -> (number, number)` | Current and maximum health. |
| `fighter:GetCharacter() -> Model?` | The character model. |
| `fighter:GetRootPart() -> BasePart?` | The character's root part. |
| `fighter:GetHead() -> BasePart?` | The head hitbox. |
| `fighter:GetBody() -> BasePart?` | The body hitbox. |
| `fighter:GetHitbox(name: string) -> BasePart?` | A hitbox by name. |
| `fighter:GetVelocity() -> Vector3` | Current velocity. |
| `fighter:GetCameraRotation() -> Vector2` | Where it's looking. |
| `fighter:IsCrouching() -> boolean` | |
| `fighter:IsInvincible() -> boolean` | |
| `fighter:GetEquippedItemName() -> string?` | Name of the item it's holding. |
| `fighter:IsSliding() -> boolean` | Other players only. |

The hitbox names are `"HitboxHead"`, `"HitboxBody"`, `"HitboxHeadSmall"` and `"HitboxBodySmall"`.

`GetCameraRotation` returns `Vector2.new(pitch, yaw)` in radians.

Your own fighter has no `IsSliding`. Check `fighter.IsLocal` first if the fighter might be you.

```luau
local script = kicia.Register({ Name = "Look Direction" })

local me = script.Fighters.GetLocal()
if me ~= nil and me:IsAlive() then
    local rotation = me:GetCameraRotation()
    local look = CFrame.fromOrientation(rotation.X, rotation.Y, 0).LookVector
    print("looking along", look)
end
```
