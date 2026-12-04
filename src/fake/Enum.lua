-- The fake Enum: each item is its name as a string. Only the enums and items game code commonly reads.

local function items(names: { string })
	local enum = {}

	for _, name in ipairs(names) do
		enum[name] = name
	end

	return enum
end

local keyCodes = {
	"Space",
	"Tab",
	"Return",
	"Backspace",
	"Escape",
	"LeftShift",
	"RightShift",
	"LeftControl",
	"RightControl",
	"LeftAlt",
	"RightAlt",
	"Up",
	"Down",
	"Left",
	"Right",
	"Zero",
	"One",
	"Two",
	"Three",
	"Four",
	"Five",
	"Six",
	"Seven",
	"Eight",
	"Nine",
	"ButtonA",
	"ButtonB",
	"ButtonX",
	"ButtonY",
	"ButtonSelect",
	"ButtonStart",
	"ButtonL1",
	"ButtonR1",
	"ButtonL2",
	"ButtonR2",
	"ButtonL3",
	"ButtonR3",
	"DPadUp",
	"DPadDown",
	"DPadLeft",
	"DPadRight",
	"Thumbstick1",
	"Thumbstick2",
	"Unknown",
}

for code = string.byte("A"), string.byte("Z") do
	table.insert(keyCodes, string.char(code))
end

return {
	AnimationPriority = items({ "Core", "Idle", "Movement", "Action", "Action2", "Action3", "Action4" }),
	ApplyStrokeMode = items({ "Contextual", "Border" }),
	ContextActionResult = items({ "Pass", "Sink" }),
	-- Roblox's ContextActionPriority items are compared by Value.
	ContextActionPriority = {
		Low = { Name = "Low", Value = 1000 },
		Medium = { Name = "Medium", Value = 2000 },
		Default = { Name = "Default", Value = 2000 },
		High = { Name = "High", Value = 3000 },
	},
	Font = items({ "Arial", "SourceSans", "SourceSansBold", "Gotham", "GothamMedium", "GothamBold", "GothamBlack" }),
	FontStyle = items({ "Normal", "Italic" }),
	FontWeight = items({ "Thin", "ExtraLight", "Light", "Regular", "Medium", "SemiBold", "Bold", "ExtraBold", "Heavy" }),
	HumanoidHealthDisplayType = items({ "DisplayWhenDamaged", "AlwaysOn", "AlwaysOff" }),
	HumanoidRigType = items({ "R6", "R15" }),
	HumanoidStateType = items({
		"FallingDown",
		"Ragdoll",
		"GettingUp",
		"Jumping",
		"Swimming",
		"Freefall",
		"Flying",
		"Landed",
		"Running",
		"RunningNoPhysics",
		"StrafingNoPhysics",
		"Climbing",
		"Seated",
		"PlatformStanding",
		"Dead",
		"Physics",
		"None",
	}),
	KeyCode = items(keyCodes),
	MouseBehavior = items({ "Default", "LockCenter", "LockCurrentPosition" }),
	NormalId = items({ "Right", "Top", "Back", "Left", "Bottom", "Front" }),
	SortDirection = items({ "Ascending", "Descending" }),
	UserInputState = items({ "Begin", "Change", "End", "Cancel", "None" }),
	UserInputType = items({
		"MouseButton1",
		"MouseButton2",
		"MouseButton3",
		"MouseWheel",
		"MouseMovement",
		"Touch",
		"Keyboard",
		"Focus",
		"Accelerometer",
		"Gyro",
		"Gamepad1",
		"Gamepad2",
		"Gamepad3",
		"Gamepad4",
		"Gamepad5",
		"Gamepad6",
		"Gamepad7",
		"Gamepad8",
		"TextInput",
		"InputMethod",
		"None",
	}),
	ZIndexBehavior = items({ "Global", "Sibling" }),
}
