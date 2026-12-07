# Datatypes and Instances

The fake environment provides several Roblox datatypes and objects.

## Globals

The sandbox exposes:

- `BrickColor`
- `CFrame`
- `Color3`
- `Enum`
- `Font`
- `Instance`
- `OverlapParams`
- `Random`
- `RaycastParams`
- `TweenInfo`
- `UDim`
- `UDim2`
- `Vector2`
- `Vector3`
- `typeof`, which names fake datatypes and instances as Roblox does (`Vector3`, `CFrame`, `Instance`, `RBXScriptSignal`, ...)

Enum items are their names as strings (`Enum.KeyCode.Q == "Q"`), except `Enum.ContextActionPriority`, whose items have a `Value`. The enums are `AnimationPriority`, `ApplyStrokeMode`, `ContextActionPriority`, `ContextActionResult`, `EasingDirection`, `EasingStyle`, `Font`, `FontStyle`, `FontWeight`, `HumanoidHealthDisplayType`, `HumanoidRigType`, `HumanoidStateType`, `KeyCode`, `Material`, `MouseBehavior`, `NormalId`, `PartType`, `PlaybackState`, `RaycastFilterType`, `SortDirection`, `UserInputState`, `UserInputType` and `ZIndexBehavior`, with the items game code commonly reads.

## Supported Instance Classes

The fake class table supports:

- `Instance`
- `DataModel`
- `Folder`
- `Model`
- `Tool`
- `Backpack`
- `Workspace`
- `BasePart`
- `Part`
- `MeshPart`
- `SpawnLocation`
- `NumberValue`
- `RemoteEvent`
- `RemoteFunction`
- `Player`
- `Players`
- `RunService`
- `CollectionService`
- `MemoryStoreService`
- `ReplicatedStorage`
- `ServerScriptService`
- `StarterPlayer`
- `StarterPlayerScripts`
- `PlayerScripts`
- `ModuleScript`
- `LocalScript`
- `ServerStorage`
- `UserInputService`
- `ContextActionService`
- `Configuration`
- `BindableFunction`
- `ObjectValue`
- `Humanoid`
- `Accessory`
- `Attachment`
- `Beam`
- `Weld`
- `WeldConstraint`
- `Decal`
- `Frame`
- `ImageLabel`
- `TextLabel`
- `BillboardGui`
- `SurfaceGui`
- `UICorner`
- `UIStroke`
- `BoxHandleAdornment`
- `CylinderHandleAdornment`
- `StyleSheet`
- `StyleRule`
- `StyleDerive`
- `StyleLink`

These classes have no behaviour beyond properties, attributes and signals, apart from the ones below. Their Roblox base classes (`GuiObject`, `LayerCollector`, `HandleAdornment`, `JointInstance`, `ValueBase`, and so on) exist for `IsA`, and can't be created.

Service classes and other non-creatable classes are created by the environment, not through `Instance.new`.

```lua
local folder = Instance.new("Folder", workspace)
folder.Name = "Things"

local part = Instance.new("Part", folder)
part.Name = "Block"

assert(workspace.Things.Block == part)
assert(part:GetFullName() == "game.Workspace.Things.Block")
```

## Instance API

Fake instances support:

- `GetFullName()`
- `FindFirstChild(name, recursive)`
- `FindFirstChildOfClass(className)`
- `FindFirstChildWhichIsA(className, recursive)`
- `WaitForChild(name, timeout)`
- `GetChildren()`
- `GetDescendants()`
- `IsA(className)`
- `GetPropertyChangedSignal(propertyName)`
- `SetAttribute(attributeName, value)`
- `GetAttribute(attributeName)`
- `ResetPropertyToDefault(propertyName)`
- `GetAttributeChangedSignal(attributeName)`
- `AddTag(tag)`
- `RemoveTag(tag)`
- `HasTag(tag)`
- `GetTags()`
- `Destroy()`
- `ClearAllChildren()`
- `Clone()`

Common signals include `Changed`, `ChildAdded`, `ChildRemoved`, `DescendantAdded`, `Destroying`, `AncestryChanged`, and `AttributeChanged`.

Modules in a mounted folder are instances before anything requires them, so `GetChildren`, `GetDescendants` and `FindFirstChild(name, true)` list them.

`BasePart` keeps `Position` and `CFrame` in sync. A `Part` starts as a block (`Shape` is `Enum.PartType.Block`); a `MeshPart` is a `BasePart` but not a `Part`, with an empty `MeshId` and `TextureID`. `NumberValue.Changed` fires with the new value when `Value` changes; other instances use the changed property name.

```lua
local value = Instance.new("NumberValue")
local changed

value.Changed:Connect(function(newValue)
	changed = newValue
end)

value.Value = 10
assert(changed == 10)
```

## Class methods

`BasePart` and `Model` support `GetPivot()` and `PivotTo(cframe)`, which moves and turns every part with the pivot. A model's pivot is its `PrimaryPart`, or else its first part.

`Humanoid` starts with Roblox's defaults (`Health` and `MaxHealth` 100, `WalkSpeed` 16) and supports:

- `GetState()` and `ChangeState(state)`, which fires `StateChanged(oldState, newState)`
- `SetStateEnabled(state, enabled)` and `GetStateEnabled(state)`
- `AddAccessory(accessory)`, which parents the accessory to the humanoid's character

When `Health` drops to 0 or below, the state becomes `Dead` and `Died` fires, once. A humanoid with the `Dead` state disabled stays alive.

```lua
local humanoid = Instance.new("Humanoid")
local died = false

humanoid.Died:Connect(function()
	died = true
end)

humanoid.Health = 0
assert(died)
```

`StyleRule` keeps properties set through `SetProperty` and `SetProperties`, and returns them from `GetProperty` and `GetProperties`. There is no style engine, so they don't change other instances.

## RBXScriptSignal

Signals support:

- `Connect(listener)`
- `ConnectPlayer(player, listener)`
- `Fire(...)`
- `FireForPlayer(player, ...)`
- `DisconnectAll()`
- `GetConnectionCount()`
- `GetDebugName()`

`:Connect` returns a `RBXScriptConnection` object.
Connections support `Disconnect()` and expose a `Connected` field.

```lua
local signal = RBXScriptSignal.new("Example")
local count = 0

local connection = signal:Connect(function()
	count += 1
end)

signal:Fire()
connection:Disconnect()
signal:Fire()

assert(count == 1)
```

`ConnectPlayer` and `FireForPlayer` let a signal deliver callbacks to one specific fake player. This is a fake-runtime testing helper used by client-targeted remote events.

## Vector2 and Vector3

`Vector2` supports `new`, `zero`, `one`, `xAxis`, `yAxis`, `Magnitude`, `Unit`, `Dot`, `Lerp`, arithmetic operators, equality, unary minus, and string conversion.

`Vector3` supports `new`, `zero`, `one`, `xAxis`, `yAxis`, `zAxis`, `Magnitude`, `Unit`, `Dot`, `Cross`, `Lerp`, arithmetic operators, equality, unary minus, and string conversion.

```lua
local a = Vector3.new(1, 2, 3)
local b = Vector3.new(4, 5, 6)

assert(a + b == Vector3.new(5, 7, 9))
assert(a:Dot(b) == 32)
```

## CFrame

`CFrame` is a position and a rotation. It supports:

- `CFrame.new(x, y, z)`
- `CFrame.new(vector3)`
- `CFrame.identity`
- `CFrame.lookAt(position, target, up)`
- `CFrame.Angles(x, y, z)`
- `CFrame.fromEulerAnglesXYZ(x, y, z)`
- `CFrame.fromEulerAnglesYXZ(x, y, z)`
- `CFrame.fromOrientation(x, y, z)`
- `CFrame.fromAxisAngle(axis, angle)`
- `CFrame.fromMatrix(position, rightVector, upVector, backVector)`
- `Position`, `Rotation`, `X`, `Y`, `Z`
- `LookVector`, `RightVector`, `UpVector`, `XVector`, `YVector`, `ZVector`
- `ToOrientation()`
- `ToEulerAnglesXYZ()`
- `Lerp(other, alpha)`
- `Inverse()`
- `ToWorldSpace(cframe)` and `ToObjectSpace(cframe)`
- `PointToWorldSpace(point)` and `PointToObjectSpace(point)`
- `VectorToWorldSpace(vector)` and `VectorToObjectSpace(vector)`
- multiplication (`CFrame * CFrame`, `CFrame * Vector3`), addition and subtraction of a `Vector3`, equality, and string conversion

Operators compose and keep rotation as in Roblox. `Lerp` moves the position but doesn't interpolate the rotation. `ToOrientation` and `ToEulerAnglesXYZ` return the angles a constructor was given, or else the angles of the rotation.

Setting a part's `Position` keeps its rotation.

## Color3

`Color3` supports:

- `Color3.new(r, g, b)`
- `Color3.fromRGB(r, g, b)`
- `Color3.fromHSV(h, s, v)`
- `ToHSV()`
- `Lerp(other, alpha)`
- `ToHex()`
- equality and string conversion

RGB components are clamped to `0..1`.

```lua
local color = Color3.fromRGB(255, 0, 128)
assert(color:ToHex() == "FF0080")
```

## UDim and UDim2

`UDim` supports `new`, addition, subtraction, equality, and string conversion.

`UDim2` supports:

- `UDim2.new(xScale, xOffset, yScale, yOffset)`
- `UDim2.fromScale(xScale, yScale)`
- `UDim2.fromOffset(xOffset, yOffset)`
- `Lerp(other, alpha)`
- addition, subtraction, equality, and string conversion

## BrickColor

`BrickColor` supports:

- `BrickColor.new(value)`
- `BrickColor.White()`
- `BrickColor.Gray()` / `BrickColor.Grey()`
- `BrickColor.Black()`
- `BrickColor.Red()`
- `BrickColor.Blue()`
- `BrickColor.Yellow()`
- `BrickColor.Green()`
- `BrickColor.random()`
- `BrickColor.palette(index)`
- `BrickColor.closest(color3)`
- equality and string conversion

Unknown names and numbers fall back to `Medium stone grey`.

## Font

`Font` is data: `Font.new(family, weight, style)`, `Font.fromName(name, weight, style)` and `Font.fromEnum(font)` make fonts with `Family`, `Weight` and `Style` (default `Regular` and `Normal`), which compare equal when all three match. `Font.fromEnum` uses the enum's name as the family.

## TweenInfo

`TweenInfo.new(time, easingStyle, easingDirection, repeatCount, reverses, delayTime)` is data with Roblox's defaults: 1 s, `Enum.EasingStyle.Quad`, `Enum.EasingDirection.Out`, no repeats, no reverse, no delay. `TweenService` takes it; see [Services](services.md).

## RaycastParams and OverlapParams

`RaycastParams.new()` and `OverlapParams.new()` make params with Roblox's defaults: an empty `FilterDescendantsInstances`, `FilterType` `Enum.RaycastFilterType.Exclude`, `CollisionGroup` `"Default"`, and `RespectCanCollide` false. RaycastParams also has `IgnoreWater`, and OverlapParams has `MaxParts` (0, no limit). `AddToFilter` takes an instance or an array of them and stores a new filter array.

Nothing casts rays or finds parts: `workspace:Raycast` and the `workspace:GetPartsIn...` methods don't exist. A test that needs hits assigns its own, and can read the params it is given.

```lua
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params:AddToFilter(workspace)

workspace.Raycast = function(_, _origin, _direction, given)
	return if given.FilterType == Enum.RaycastFilterType.Include then nil else {}
end

assert(workspace:Raycast(Vector3.zero, Vector3.new(0, -10, 0), params) == nil)
```

## Random

`Random.new(seed)` returns a deterministic random object when a seed is provided.

Random objects support:

- `Clone()`
- `NextNumber(min, max)`
- `NextInteger(min, max)`
- `NextUnitVector()`
- `Shuffle(table)`

```lua
local random = Random.new(123)
local clone = random:Clone()

assert(random:NextInteger(1, 10) == clone:NextInteger(1, 10))
```
