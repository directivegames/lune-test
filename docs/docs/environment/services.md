# Services

Fake services are created through `game:GetService("...")`. The same service object is returned each time within a given environment.

```lua
local replicatedStorage = game:GetService("ReplicatedStorage")
assert(replicatedStorage == game:GetService("ReplicatedStorage"))
```

By default, these services are available:

- `CollectionService`
- `ContextActionService`
- `MemoryStoreService`
- `Players`
- `ReplicatedFirst`, whose `RemoveDefaultLoadingScreen()` does nothing
- `ReplicatedStorage`
- `RunService`
- `ServerScriptService`
- `ServerStorage`
- `StarterPlayer`
- `TweenService`, whose tweens finish at once (see below)
- `UserInputService`
- `Workspace`

Use `availableServices` when creating an environment to limit or extend the service list. It must be a map of `serviceName = true/false` entries.

```lua
local env = createEnvironment({
	availableServices = {
		ReplicatedStorage = true,
		MyCustomService = true,
	},
	serviceOverrides = {
		MyCustomService = {
			Ping = function()
				return "pong"
			end,
		},
	},
})

env:install()
assert(game:GetService("MyCustomService"):Ping() == "pong")
env:uninstall()
```

## Instance Services

Generic services such as `ReplicatedStorage`, `ServerScriptService`, `StarterPlayer`, and `Workspace` are fake instances. Mounted modules are parented under these services and can be resolved lazily when a test accesses them.

```lua
local shared = game:GetService("ReplicatedStorage")
local module = require(shared.SomeModule)
```

## RunService

`RunService` exposes:

- `Heartbeat`
- `Stepped`
- `RenderStepped`
- `IsStudio()`
- `IsServer()`
- `IsClient()`

The three signals fire when the scheduler advances by a positive amount.

```lua
local env = getEnvironment()
local runService = game:GetService("RunService")

local dt
runService.Heartbeat:Connect(function(deltaTime)
	dt = deltaTime
end)

env.scheduler:advance(0.25)
assert(dt == 0.25)
```

`IsStudio`, `IsServer`, and `IsClient` read from environment config flags.

## Players

`Players` exposes:

- `LocalPlayer`
- `PlayerAdded`
- `PlayerRemoving`
- `GetPlayers()`
- `GetPlayerByUserId(userId)`

In a client-capable environment, a default `LocalPlayer` is created unless `activePlayers` is provided.

```lua
local env = getEnvironment()
local players = game:GetService("Players")

local player = env:addPlayer({
	name = "TestPlayer",
	userId = 42,
	createCharacter = true,
})

assert(players:GetPlayerByUserId(42) == player)
assert(player.Character ~= nil)
```

Player helpers on the environment include `addPlayer`, `assignLocalPlayer`, `getPlayers`, `removePlayer`, and `replaceCharacter`.

Players have `CharacterAdded`, `CharacterRemoving` and `CharacterAppearanceLoaded`, which fires right after `CharacterAdded`; `HasAppearanceLoaded()` is always true.

## UserInputService

There is no input device: `IsKeyDown` and `IsMouseButtonPressed` return false, `GetMouseLocation()` returns `Vector2.zero`, `GetLastInputType()` returns `Enum.UserInputType.Keyboard`, `GetFocusedTextBox()` returns nil, and `MouseBehavior` is `Enum.MouseBehavior.Default`. Fire `InputBegan`, `InputEnded`, `InputChanged` and `LastInputTypeChanged` to simulate input, or assign your own functions to the service.

```lua
local userInput = game:GetService("UserInputService")

userInput.IsKeyDown = function(_, keyCode)
	return keyCode == Enum.KeyCode.W
end

assert(userInput:IsKeyDown(Enum.KeyCode.W))
```

## TweenService

`TweenService:Create(instance, tweenInfo, goals)` returns a tween with `Instance`, `TweenInfo`, `PlaybackState` and `Completed`. Nothing animates: `Play()` sets every goal on the instance at once, sets `PlaybackState` to `Enum.PlaybackState.Completed` and fires `Completed` with it. `Pause()` and `Cancel()` change the state of a tween that hasn't finished, and `Cancel()` fires `Completed` with `Cancelled`. A test reads the end state after `Play()`.

```lua
local tweens = game:GetService("TweenService")
local tween = tweens:Create(part, TweenInfo.new(0.5), { Transparency = 1 })
tween:Play()
assert(part.Transparency == 1)
```

## ContextActionService

`BindAction(name, callback, createTouchButton, ...inputs)`, `BindActionAtPriority(name, callback, createTouchButton, priority, ...inputs)`, `UnbindAction`, `UnbindAllActions`, `GetBoundActionInfo` and `GetAllBoundActionInfo` work as in Roblox: the info has `inputTypes`, `priorityLevel`, `createTouchButton` and `stackOrder`, and no callback. `BindAction` binds at `Enum.ContextActionPriority.Default.Value`.

Nothing presses keys, so a bound callback never runs. To press one, assign your own bind function to the service and keep the callback it gets:

```lua
local actions = game:GetService("ContextActionService")
local confirm

actions.BindActionAtPriority = function(_, _name, callback, _createTouchButton, _priority, ...)
	if table.find({ ... }, Enum.KeyCode.ButtonA) then
		confirm = callback
	end
end

actions:BindActionAtPriority("Confirm", function(_, state)
	return if state == Enum.UserInputState.Begin then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonA)

assert(confirm("Confirm", Enum.UserInputState.Begin, {}) == Enum.ContextActionResult.Sink)
```

## CollectionService

`CollectionService` supports:

- `AddTag(instance, tag)`
- `RemoveTag(instance, tag)`
- `HasTag(instance, tag)`
- `GetTagged(tag)`
- `GetInstanceAddedSignal(tag)`
- `GetInstanceRemovedSignal(tag)`

Instances also expose matching tag helpers:

- `instance:AddTag(tag)`
- `instance:RemoveTag(tag)`
- `instance:HasTag(tag)`
- `instance:GetTags()`

`GetTagged` only returns tagged instances that are currently in the fake data model.

```lua
local collectionService = game:GetService("CollectionService")
local part = Instance.new("Part", workspace)

collectionService:AddTag(part, "Interactable")
assert(part:HasTag("Interactable"))
assert(collectionService:GetTagged("Interactable")[1] == part)
```

## MemoryStoreService

`MemoryStoreService` provides in-memory sorted maps and queues.

Sorted maps support:

- `GetAsync(key)`
- `SetAsync(key, value, expirationSeconds, sortKey)`
- `UpdateAsync(key, transform, expirationSeconds)`
- `RemoveAsync(key)`
- `GetRangeAsync(sortDirection, count)`
- `ListItemsAsync()`

```lua
local map = game:GetService("MemoryStoreService"):GetSortedMap("scores")

map:SetAsync("player-a", 10, nil, 10)
map:SetAsync("player-b", 25, nil, 25)

local top = map:GetRangeAsync(Enum.SortDirection.Descending, 1)
assert(top[1].key == "player-b")
```

Queues support:

- `AddAsync(value, expirationSeconds, priority)`
- `ReadAsync(count, allOrNothing, waitTimeout)`
- `RemoveAsync(reservationId)`
- `GetSizeAsync(excludeInvisible)`

```lua
local queue = game:GetService("MemoryStoreService"):GetQueue("jobs")

queue:AddAsync("first")

local values, reservationId = queue:ReadAsync(1)
assert(values[1] == "first")

queue:RemoveAsync(reservationId)
assert(queue:GetSizeAsync() == 0)
```

The fake service also has `SetAdapter(name, adapter)` and `GetAdapter(name)` for test-owned persistence adapters.
