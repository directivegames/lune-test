local ClassData = {}

local nonCreatableClasses = {
	CollectionService = true,
	MemoryStoreService = true,
	RunService = true,
	DataModel = true,
	ReplicatedFirst = true,
	ReplicatedStorage = true,
	TweenService = true,
	ServerScriptService = true,
	StarterPlayer = true,
	StarterPlayerScripts = true,
	PlayerScripts = true,
	ServerStorage = true,
	UserInputService = true,
	ContextActionService = true,
	-- Abstract base classes.
	Accoutrement = true,
	FaceInstance = true,
	GuiBase = true,
	PVInstance = true,
	GuiBase2d = true,
	GuiBase3d = true,
	GuiObject = true,
	HandleAdornment = true,
	JointInstance = true,
	LayerCollector = true,
	PVAdornment = true,
	StyleBase = true,
	SurfaceGuiBase = true,
	UIBase = true,
	UIComponent = true,
	ValueBase = true,
}

local parentByClass = {
	Instance = nil,
	DataModel = "Instance",
	Folder = "Instance",
	PVInstance = "Instance",
	Model = "PVInstance",
	Tool = "Model",
	Backpack = "Folder",
	Workspace = "Model",
	BasePart = "PVInstance",
	Part = "BasePart",
	MeshPart = "BasePart",
	SpawnLocation = "BasePart",
	NumberValue = "Instance",
	RemoteEvent = "Instance",
	RemoteFunction = "Instance",
	Player = "Instance",
	Players = "Instance",
	RunService = "Instance",
	CollectionService = "Instance",
	MemoryStoreService = "Instance",
	ReplicatedFirst = "Instance",
	ReplicatedStorage = "Instance",
	TweenService = "Instance",
	ServerScriptService = "Instance",
	StarterPlayer = "Instance",
	StarterPlayerScripts = "Instance",
	PlayerScripts = "Instance",
	ModuleScript = "Instance",
	LocalScript = "Instance",
	ServerStorage = "Instance",
	UserInputService = "Instance",
	ContextActionService = "Instance",
	Configuration = "Instance",
	BindableFunction = "Instance",
	ValueBase = "Instance",
	ObjectValue = "ValueBase",
	Humanoid = "Instance",
	Accoutrement = "Instance",
	Accessory = "Accoutrement",
	Attachment = "Instance",
	Beam = "Instance",
	JointInstance = "Instance",
	Weld = "JointInstance",
	WeldConstraint = "Instance",
	FaceInstance = "Instance",
	Decal = "FaceInstance",
	GuiBase = "Instance",
	GuiBase2d = "GuiBase",
	GuiObject = "GuiBase2d",
	Frame = "GuiObject",
	ImageLabel = "GuiObject",
	TextLabel = "GuiObject",
	LayerCollector = "GuiBase2d",
	BillboardGui = "LayerCollector",
	SurfaceGuiBase = "LayerCollector",
	SurfaceGui = "SurfaceGuiBase",
	UIBase = "Instance",
	UIComponent = "UIBase",
	UICorner = "UIComponent",
	UIStroke = "UIComponent",
	GuiBase3d = "GuiBase",
	PVAdornment = "GuiBase3d",
	HandleAdornment = "PVAdornment",
	BoxHandleAdornment = "HandleAdornment",
	CylinderHandleAdornment = "HandleAdornment",
	StyleBase = "Instance",
	StyleSheet = "StyleBase",
	StyleRule = "StyleBase",
	StyleDerive = "Instance",
	StyleLink = "Instance",
}

local defaultPropsByClass = {
	Instance = {},
	DataModel = {},
	Folder = {},
	Model = {},
	Tool = {
		RequiresHandle = false,
		Enabled = true,
	},
	Backpack = {},
	Workspace = {},
	BasePart = {
		Anchored = false,
		CanCollide = true,
		Transparency = 0,
	},
	Part = {
		Shape = "Block",
	},
	MeshPart = {
		MeshId = "",
		TextureID = "",
	},
	SpawnLocation = {
		Neutral = true,
	},
	NumberValue = {
		Value = 0,
	},
	RemoteEvent = {},
	RemoteFunction = {},
	Player = {
		UserId = 0,
		AccountAge = 0,
		MembershipType = "None",
	},
	Players = {},
	RunService = {},
	CollectionService = {},
	MemoryStoreService = {},
	ReplicatedStorage = {},
	ServerScriptService = {},
	StarterPlayer = {},
	StarterPlayerScripts = {},
	PlayerScripts = {},
	ModuleScript = {},
	LocalScript = {},
	Humanoid = {
		Health = 100,
		MaxHealth = 100,
		WalkSpeed = 16,
		JumpPower = 50,
		JumpHeight = 7.2,
		UseJumpPower = false,
		Jump = false,
	},
}

function ClassData.getParent(className: string): string?
	return parentByClass[className]
end

function ClassData.isSupported(className: string): boolean
	return parentByClass[className] ~= nil or className == "Instance"
end

function ClassData.isCreatable(className: string): boolean
	return not nonCreatableClasses[className]
end

function ClassData.isA(className: string, targetClassName: string): boolean
	local cursor = className

	while cursor ~= nil do
		if cursor == targetClassName then
			return true
		end

		cursor = parentByClass[cursor]
	end

	return false
end

function ClassData.getDefaults(className: string)
	local merged = {}
	local lineage = {}
	local cursor = className

	while cursor ~= nil do
		table.insert(lineage, 1, cursor)
		cursor = parentByClass[cursor]
	end

	for _, ancestor in ipairs(lineage) do
		for key, value in pairs(defaultPropsByClass[ancestor] or {}) do
			merged[key] = value
		end
	end

	return merged
end

function ClassData.list()
	local names = {}

	for className in pairs(parentByClass) do
		table.insert(names, className)
	end

	table.sort(names)

	return names
end

return ClassData
