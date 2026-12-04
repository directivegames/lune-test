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


function m.humanoidDiesOnceWhenHealthReachesZero()
	local env = createEnvironment({
		activePlayers = {},
	})
	local humanoid = env.Instance.new("Humanoid")
	local deaths = 0
	local states = {}

	humanoid.Died:Connect(function()
		deaths += 1
	end)
	humanoid.StateChanged:Connect(function(oldState, newState)
		table.insert(states, `{oldState}>{newState}`)
	end)

	humanoid.Health = 40
	humanoid.Health = 0
	humanoid.Health = -5

	assertEqual(deaths, 1)
	assertEqual(humanoid:GetState(), "Dead")
	assertEqual(table.concat(states, ","), "None>Dead")
end

function m.humanoidWithDeadStateDisabledSurvivesZeroHealth()
	local env = createEnvironment({
		activePlayers = {},
	})
	local humanoid = env.Instance.new("Humanoid")
	local died = false

	humanoid.Died:Connect(function()
		died = true
	end)
	humanoid:SetStateEnabled("Dead", false)
	humanoid.Health = 0

	assert(not died)
	assert(not humanoid:GetStateEnabled("Dead"))
	assert(humanoid:GetStateEnabled("Jumping"))
end

function m.humanoidAddsAccessoriesToItsCharacter()
	local env = createEnvironment({
		activePlayers = {},
	})
	local character = env.Instance.new("Model")
	local humanoid = env.Instance.new("Humanoid", character)
	local hat = env.Instance.new("Accessory")

	humanoid:AddAccessory(hat)

	assertEqual(hat.Parent, character)
	assertError(function()
		humanoid:AddAccessory(env.Instance.new("Folder"))
	end, "Accessory")
end

function m.classMethodsBelongToTheirClass()
	local env = createEnvironment({
		activePlayers = {},
	})

	assertEqual(env.Instance.new("Folder").ChangeState, nil)
	assertEqual(env.Instance.new("Folder").GetPivot, nil)
end

function m.modelPivotMovesEveryPart()
	local env = createEnvironment({
		activePlayers = {},
	})
	local model = env.Instance.new("Model")
	local base = env.Instance.new("Part", model)
	local top = env.Instance.new("Part", model)
	base.Position = Vector3.new(1, 0, 0)
	top.Position = Vector3.new(1, 5, 0)

	assertEqual(model:GetPivot().Position, Vector3.new(1, 0, 0))

	model.PrimaryPart = top
	model:PivotTo(CFrame.new(10, 10, 10))

	assertEqual(top.Position, Vector3.new(10, 10, 10))
	assertEqual(base.Position, Vector3.new(10, 5, 10))

	base:PivotTo(CFrame.new(0, 1, 0))
	assertEqual(base.Position, Vector3.new(0, 1, 0))
end

function m.styleRuleKeepsItsProperties()
	local env = createEnvironment({
		activePlayers = {},
	})
	local rule = env.Instance.new("StyleRule")

	rule:SetProperties({ TextSize = 14, Font = "Gotham" })
	rule:SetProperty("TextSize", 18)

	assertEqual(rule:GetProperty("TextSize"), 18)
	assertEqual(rule:GetProperties().Font, "Gotham")
end

return m
