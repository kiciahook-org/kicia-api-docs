--!strict
-- Types for `kicia`, KiciaHook's script API.
-- Add this file to luau-lsp as a definitions file for autocomplete and type checking.
-- `kicia` and the types here are global, so a script uses them directly.

export type Connection = {
    Disconnect: (self: Connection) -> (),
}

export type Event<T...> = {
    Connect: (self: Event<T...>, callback: (T...) -> ()) -> Connection,
}

export type FramePhase = "PreCameraRender" | "PreRender" | "PreSimulation" | "Heartbeat"

export type Scope = {
    IsActive: (self: Scope) -> boolean,
    OnFrame: (self: Scope, phase: FramePhase, callback: (deltaTime: number) -> ()) -> (),
    Connect: (self: Scope, event: Event<...any> | RBXScriptSignal, callback: (...any) -> ()) -> (),
    Delay: (self: Scope, seconds: number, callback: () -> ()) -> (),
    Spawn: (self: Scope, callback: (...any) -> (), ...any) -> (),
    Add: (self: Scope, cleanup: (() -> ()) | Connection) -> (),
    SetServerCFrame: (self: Scope, cframe: CFrame?) -> (),
    -- Degrees.
    SetViewAngles: (self: Scope, pitch: number?, yaw: number?) -> (),
    -- Vector2.new(pitch, yaw), in radians.
    SetCameraRotation: (self: Scope, rotation: Vector2?) -> (),
}

export type Value<T> = {
    Get: (self: Value<T>) -> T,
    Set: (self: Value<T>, value: T) -> (),
    OnChanged: (self: Value<T>, callback: (value: T) -> ()) -> Connection,
}

export type ReadOnlyValue<T> = {
    Get: (self: ReadOnlyValue<T>) -> T,
    OnChanged: (self: ReadOnlyValue<T>, callback: (value: T) -> ()) -> Connection,
}

export type LabelHandle = {
    SetText: (self: LabelHandle, text: string) -> (),
}

export type ToggleOptions = { Label: string, Tooltip: string?, Default: boolean? }
export type SliderOptions = {
    Label: string,
    Tooltip: string?,
    Min: number,
    Max: number,
    Step: number?,
    Suffix: string?,
    Default: number?,
}
export type DropdownOptions = { Label: string, Tooltip: string?, Options: { string }, Default: string? }
export type MultiDropdownOptions = { Label: string, Tooltip: string?, Options: { string }, Default: { string }? }
export type ColorOptions = { Label: string, Tooltip: string?, Default: Color3? }
export type TextBoxOptions = { Label: string, Tooltip: string?, Placeholder: string?, Default: string? }
export type KeybindOptions = { Label: string, Tooltip: string?, Mode: ("Hold" | "Toggle")? }
export type ButtonOptions = { Label: string, Tooltip: string?, OnClick: () -> () }
export type LabelOptions = { Label: string, Tooltip: string? }

export type Settings = {
    AddToggle: (self: Settings, options: ToggleOptions) -> Value<boolean>,
    AddSlider: (self: Settings, options: SliderOptions) -> Value<number>,
    AddDropdown: (self: Settings, options: DropdownOptions) -> Value<string>,
    AddMultiDropdown: (self: Settings, options: MultiDropdownOptions) -> Value<{ string }>,
    AddColor: (self: Settings, options: ColorOptions) -> Value<Color3>,
    AddTextBox: (self: Settings, options: TextBoxOptions) -> Value<string>,
    AddKeybind: (self: Settings, options: KeybindOptions) -> ReadOnlyValue<boolean>,
    AddButton: (self: Settings, options: ButtonOptions) -> (),
    AddLabel: (self: Settings, options: LabelOptions) -> LabelHandle,
}

export type Feature = {
    Name: string,
    Settings: Settings,
    OnEnabled: (self: Feature, callback: (scope: Scope) -> ()) -> (),
    IsEnabled: (self: Feature) -> boolean,
}

export type HitboxName = "HitboxHead" | "HitboxBody" | "HitboxHeadSmall" | "HitboxBodySmall"

export type Fighter = {
    Player: Player,
    IsLocal: boolean,
    IsEnemy: (self: Fighter) -> boolean,
    IsAlive: (self: Fighter) -> boolean,
    GetHealth: (self: Fighter) -> (number, number),
    GetCharacter: (self: Fighter) -> Model?,
    GetRootPart: (self: Fighter) -> BasePart?,
    GetHead: (self: Fighter) -> BasePart?,
    GetBody: (self: Fighter) -> BasePart?,
    GetHitbox: (self: Fighter, name: HitboxName | string) -> BasePart?,
    GetVelocity: (self: Fighter) -> Vector3,
    -- Vector2.new(pitch, yaw), in radians.
    GetCameraRotation: (self: Fighter) -> Vector2,
    IsCrouching: (self: Fighter) -> boolean,
    IsInvincible: (self: Fighter) -> boolean,
    GetEquippedItemName: (self: Fighter) -> string?,
    -- Other players only. nil on your own fighter.
    IsSliding: ((self: Fighter) -> boolean)?,
}

export type Hit = { Part: BasePart, Offset: Vector3? }

export type GunInfo = {
    IsRaycast: boolean?,
    IsProjectile: boolean?,
    ProjectileSpeed: number?,
    ProjectileGravity: number?,
    ProjectileLifetime: number?,
    ShootCooldown: number?,
    ShootDamage: number?,
    ShootSpread: number?,
    ShootPellets: number?,
    BurstCount: number?,
    MaxAmmo: number?,
    DamageType: ("Bullet" | "Projectile" | "Splash")?,
}

export type Gun = {
    Name: string,
    Type: "Gun",
    Equip: (self: Gun) -> (),
    IsEquipped: (self: Gun) -> boolean,
    Info: GunInfo,
    ShootAt: (self: Gun, origin: CFrame, direction: CFrame, hit: Hit?) -> (),
    Reload: (self: Gun) -> boolean,
    GetAmmo: (self: Gun) -> number,
    GetAmmoReserve: (self: Gun) -> number,
    IsReloading: (self: Gun) -> boolean,
    IsOnShootCooldown: (self: Gun) -> boolean,
    GetShootTimeRemaining: (self: Gun) -> number,
}

export type Melee = {
    Name: string,
    Type: "Melee",
    Equip: (self: Melee) -> (),
    IsEquipped: (self: Melee) -> boolean,
    Attack: (self: Melee, origin: CFrame, direction: CFrame, hit: Hit?) -> (),
    HeavyAttack: (self: Melee, origin: CFrame, direction: CFrame, hit: Hit?) -> (),
    Dash: (self: Melee) -> (),
    IsOnDashCooldown: (self: Melee) -> boolean,
}

export type Throwable = {
    Name: string,
    Type: "Throwable",
    Equip: (self: Throwable) -> (),
    IsEquipped: (self: Throwable) -> boolean,
    WindUp: (self: Throwable) -> boolean,
    ThrowAt: (self: Throwable, cameraCFrame: CFrame, detonateDelay: number?) -> boolean,
    IsOnCooldown: (self: Throwable) -> boolean,
}

export type CustomItem = {
    Name: string,
    Type: "Custom",
    Equip: (self: CustomItem) -> (),
    IsEquipped: (self: CustomItem) -> boolean,
    Reload: (self: CustomItem) -> (),
    GetAmmo: (self: CustomItem) -> number?,
    GetAmmoReserve: (self: CustomItem) -> number?,
    IsReloading: (self: CustomItem) -> boolean,
}

-- Check `item.Type` to narrow an item to its kind.
export type Item = Gun | Melee | Throwable | CustomItem

export type Shot = {
    Item: Item?,
    Kind: "StartShooting" | "StartAiming" | "FinishAiming",
    Origin: CFrame,
    Direction: CFrame,
    HitPart: BasePart?,
    HitOffset: Vector3?,
}

export type OutgoingInput = { ObjectId: string, Type: string, Args: any }
export type IncomingEvent = { Name: string, ObjectId: string, Args: any }

export type HitInfo = { Player: Player?, Character: Model, Part: BasePart, Damage: number, IsHeadshot: boolean }
export type EliminationInfo = { Player: Player?, Character: Model }
export type ShotInfo = { Item: Item, HitPositions: { Vector3 } }

export type GameMode = "Standard" | "Tower"
export type RoundStatus = "RoundStarting" | "RoundStarted" | "RoundFinished" | "GameOver"

export type NotifyIntent = "info" | "success" | "warning" | "error"

-- The script handle that `kicia.Register` returns.
export type Script = {
    Name: string,
    Feature: (self: Script, options: { Name: string, Keybind: boolean? }) -> Feature,
    Destroy: (self: Script) -> (),
    Fighters: {
        GetLocal: () -> Fighter?,
        GetAll: () -> { Fighter },
        GetEnemies: () -> { Fighter },
        GetByPlayer: (player: Player) -> Fighter?,
        Added: Event<Fighter>,
        Removed: Event<Fighter>,
    },
    Items: {
        GetEquipped: () -> Item?,
        GetAll: () -> { Item },
        FindByName: (name: string) -> Item?,
        PickLoadoutAsync: (names: { string }) -> boolean,
    },
    Control: {
        GetServerCFrame: () -> CFrame?,
        Input: (kind: "StartShooting" | "StartAiming") -> (),
        QuickAttack: (kind: "Melee" | "Utility") -> (),
    },
    Hooks: {
        OnBeforeShot: (callback: (shot: Shot) -> (Shot | false)?) -> Connection,
        OnOutgoingInput: (callback: (input: OutgoingInput) -> boolean?) -> Connection,
        OnIncoming: (eventNames: { string }, callback: (event: IncomingEvent) -> boolean?) -> Connection,
    },
    Events: {
        Spawned: Event<>,
        Died: Event<>,
        DamageTaken: Event<number, number>,
        HitLanded: Event<HitInfo>,
        Eliminated: Event<EliminationInfo>,
        ShotFired: Event<ShotInfo>,
        GameModeChanged: Event<GameMode>,
        RoundStatusChanged: Event<RoundStatus>,
        MapChanged: Event<string?>,
    },
    World: {
        GetMapRaycastParams: () -> RaycastParams?,
        GetMapOverlapParams: () -> OverlapParams?,
    },
    Data: {
        -- Round trip, in seconds.
        GetPing: () -> number,
        GetServerTime: () -> number,
        GetGameMode: () -> GameMode,
    },
    Ui: {
        Notify: (text: string, options: { Intent: NotifyIntent?, Lifetime: number? }?) -> (),
    },
    Esp: {
        AddFlag: (callback: (player: Player) -> (string?, Color3?)) -> Connection,
    },
}

export type Kicia = {
    Register: (options: { Name: string }) -> Script,
}

declare kicia: Kicia
