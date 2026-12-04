local TestHelpers = require("@test/test_helpers")
local assertEqual = TestHelpers.assertEqual
local assertError = TestHelpers.assertError

local m = {}

function m.guiAndConstraintClassesFollowRobloxInheritance()
	local env = createEnvironment({
		activePlayers = {},
	})

	local frame = env.Instance.new("Frame")
	assert(frame:IsA("GuiObject"))
	assert(frame:IsA("GuiBase2d"))
	assert(env.Instance.new("ImageLabel"):IsA("GuiObject"))
	assert(env.Instance.new("TextLabel"):IsA("GuiObject"))
	assert(env.Instance.new("BillboardGui"):IsA("LayerCollector"))
	assert(env.Instance.new("SurfaceGui"):IsA("SurfaceGuiBase"))
	assert(env.Instance.new("UICorner"):IsA("UIComponent"))
	assert(env.Instance.new("UIStroke"):IsA("UIComponent"))
	assert(env.Instance.new("BoxHandleAdornment"):IsA("HandleAdornment"))
	assert(env.Instance.new("CylinderHandleAdornment"):IsA("PVAdornment"))
	assert(env.Instance.new("Weld"):IsA("JointInstance"))
	assert(not env.Instance.new("WeldConstraint"):IsA("JointInstance"))
	assert(env.Instance.new("Decal"):IsA("FaceInstance"))
	assert(env.Instance.new("Accessory"):IsA("Accoutrement"))
	assert(env.Instance.new("ObjectValue"):IsA("ValueBase"))
	assert(env.Instance.new("StyleRule"):IsA("StyleBase"))
	assert(env.Instance.new("StyleSheet"):IsA("StyleBase"))

	for _, className in ipairs({
		"Attachment",
		"Beam",
		"BindableFunction",
		"Configuration",
		"StyleDerive",
		"StyleLink",
	}) do
		assertEqual(env.Instance.new(className).ClassName, className)
	end
end

function m.abstractClassesAreNotCreatable()
	local env = createEnvironment({
		activePlayers = {},
	})

	assertError(function()
		env.Instance.new("GuiObject")
	end)
	assertError(function()
		env.Instance.new("HandleAdornment")
	end)
end

function m.humanoidHasRobloxDefaults()
	local env = createEnvironment({
		activePlayers = {},
	})
	local humanoid = env.Instance.new("Humanoid")

	assertEqual(humanoid.Health, 100)
	assertEqual(humanoid.MaxHealth, 100)
	assertEqual(humanoid.WalkSpeed, 16)
end

return m
