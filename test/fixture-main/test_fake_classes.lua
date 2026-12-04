local TestHelpers = require("@test/test_helpers")

local assertClose = TestHelpers.assertClose
local assertColor3Equal = TestHelpers.assertColor3Equal
local assertEqual = TestHelpers.assertEqual
local assertUDim2Equal = TestHelpers.assertUDim2Equal
local assertUDimEqual = TestHelpers.assertUDimEqual
local assertVector2Equal = TestHelpers.assertVector2Equal
local assertVector3Equal = TestHelpers.assertVector3Equal

local m = {}

function m.vector2DefaultsAndConstants()
	assertVector2Equal(Vector2.new(), 0, 0)
	assertEqual(Vector2.zero, Vector2.new(0, 0))
	assertEqual(Vector2.one, Vector2.new(1, 1))
	assertEqual(Vector2.xAxis, Vector2.new(1, 0))
	assertEqual(Vector2.yAxis, Vector2.new(0, 1))
end

function m.vector2ArithmeticAndHelpers()
	local a = Vector2.new(10, 20)
	local b = Vector2.new(4, 5)

	assertVector2Equal(a + b, 14, 25)
	assertVector2Equal(a - b, 6, 15)
	assertVector2Equal(a * 2, 20, 40)
	assertVector2Equal(3 * b, 12, 15)
	assertVector2Equal(a / 2, 5, 10)
	assertVector2Equal(-b, -4, -5)
	assertEqual(a:Dot(b), 140)
	assertVector2Equal(a:Lerp(b, 0.25), 8.5, 16.25)
	assertEqual(tostring(Vector2.new(7, 8)), "7, 8")
end

function m.vector3ArithmeticAndCrossProduct()
	local a = Vector3.new(3, 4, 5)
	local b = Vector3.new(1, 2, 3)

	assertVector3Equal(a + b, 4, 6, 8)
	assertVector3Equal(a - b, 2, 2, 2)
	assertVector3Equal(a * 2, 6, 8, 10)
	assertVector3Equal(2 * b, 2, 4, 6)
	assertVector3Equal(a / 2, 1.5, 2, 2.5)
	assertVector3Equal(-b, -1, -2, -3)
	assertEqual(a:Dot(b), 26)
	assertVector3Equal(Vector3.xAxis:Cross(Vector3.yAxis), 0, 0, 1)
	assertEqual(tostring(Vector3.new(7, 8, 9)), "7, 8, 9")
end

function m.vector3HelpersAndConstants()
	assertVector3Equal(Vector3.new(), 0, 0, 0)
	assertEqual(Vector3.zero, Vector3.new(0, 0, 0))
	assertEqual(Vector3.one, Vector3.new(1, 1, 1))
	assertEqual(Vector3.xAxis, Vector3.new(1, 0, 0))
	assertEqual(Vector3.yAxis, Vector3.new(0, 1, 0))
	assertEqual(Vector3.zAxis, Vector3.new(0, 0, 1))
	assertVector3Equal(Vector3.new(0, 0, 0):Lerp(Vector3.new(8, 4, 2), 0.5), 4, 2, 1)
end

function m.udimArithmetic()
	local a = UDim.new(0.5, 12)
	local b = UDim.new(0.25, -2)

	assertUDimEqual(UDim.new(), 0, 0)
	assertUDimEqual(a + b, 0.75, 10)
	assertUDimEqual(a - b, 0.25, 14)
	assertEqual(tostring(UDim.new(1, 8)), "1, 8")
end

function m.udim2ConstructorsAndLerp()
	local a = UDim2.new(0.5, 12, 1, 4)
	local b = UDim2.fromOffset(20, 10)

	assertUDim2Equal(UDim2.fromScale(1, 0.25), 1, 0, 0.25, 0)
	assertUDim2Equal(b, 0, 20, 0, 10)
	assertUDim2Equal(a + b, 0.5, 32, 1, 14)
	assertUDim2Equal(a - b, 0.5, -8, 1, -6)
	assertUDim2Equal(a:Lerp(UDim2.new(1, 20, 0, 10), 0.5), 0.75, 16, 0.5, 7)
	assertEqual(tostring(UDim2.new(1, 2, 3, 4)), "1, 2, 3, 4")
end

function m.color3RgbHexAndClamp()
	local clamped = Color3.new(-0.5, 0.5, 2)

	assertColor3Equal(clamped, Color3.new(0, 0.5, 1))
	assertColor3Equal(Color3.fromRGB(255, 128, 0), Color3.new(1, 128 / 255, 0))
	assertEqual(Color3.fromRGB(255, 128, 0):ToHex(), "FF8000")
	assertEqual(tostring(Color3.new(1, 0.5, 0)), "1, 0.5, 0")
end

function m.color3HsvRoundTripAndLerp()
	local color = Color3.fromHSV(0.25, 0.75, 0.8)
	local h, s, v = color:ToHSV()

	assertClose(h, 0.25, 1e-6, "hue")
	assertClose(s, 0.75, 1e-6, "saturation")
	assertClose(v, 0.8, 1e-6, "value")
	assertColor3Equal(Color3.new(0, 0, 0):Lerp(Color3.new(1, 0.5, 0.25), 0.5), Color3.new(0.5, 0.25, 0.125))
end

function m.cframeConstructionAndOperators()
	local position = Vector3.new(1, 2, 3)
	local base = CFrame.new(position)
	local offset = CFrame.new(4, 5, 6)

	assertEqual(base.Position, position)
	assertEqual(base, CFrame.new(1, 2, 3))
	assertEqual(CFrame.identity, CFrame.new(0, 0, 0))
	assertEqual(base * offset, CFrame.new(5, 7, 9))
	assertVector3Equal(base * Vector3.new(10, 20, 30), 11, 22, 33)
	assertEqual(base + Vector3.new(2, 3, 4), CFrame.new(3, 5, 7))
	assertEqual(base - Vector3.new(1, 1, 1), CFrame.new(0, 1, 2))
	assertEqual(base:Inverse(), CFrame.new(-1, -2, -3))
	assertEqual(base:Lerp(CFrame.new(5, 6, 7), 0.5), CFrame.new(3, 4, 5))
	assertEqual(tostring(base), "1, 2, 3")
end

function m.cframeOrientationAndLookAt()
	local rotated = CFrame.Angles(0.1, 0.2, 0.3)
	local x, y, z = rotated:ToOrientation()
	local ex, ey, ez = rotated:ToEulerAnglesXYZ()
	local fx, fy, fz = CFrame.fromEulerAnglesXYZ(0.4, 0.5, 0.6):ToOrientation()
	local ox, oy, oz = CFrame.fromOrientation(0.7, 0.8, 0.9):ToOrientation()
	local lookAt = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -10))

	assertClose(x, 0.1, 1e-6, "orientation x")
	assertClose(y, 0.2, 1e-6, "orientation y")
	assertClose(z, 0.3, 1e-6, "orientation z")
	assertClose(ex, 0.1, 1e-6, "euler x")
	assertClose(ey, 0.2, 1e-6, "euler y")
	assertClose(ez, 0.3, 1e-6, "euler z")
	assertClose(fx, 0.4, 1e-6, "fromEuler x")
	assertClose(fy, 0.5, 1e-6, "fromEuler y")
	assertClose(fz, 0.6, 1e-6, "fromEuler z")
	assertClose(ox, 0.7, 1e-6, "fromOrientation x")
	assertClose(oy, 0.8, 1e-6, "fromOrientation y")
	assertClose(oz, 0.9, 1e-6, "fromOrientation z")
	assertVector3Equal(lookAt.LookVector, 0, 0, -1)
end

local function assertVectorClose(actual, expected, label)
	assertClose((actual - expected).Magnitude, 0, 1e-6, label)
end

function m.vectorMagnitudeAndUnit()
	assertEqual(Vector3.new(2, 3, 6).Magnitude, 7)
	assertVector3Equal(Vector3.new(0, 0, 5).Unit, 0, 0, 1)
	assertEqual(Vector2.new(3, 4).Magnitude, 5)
	assertVector2Equal(Vector2.new(0, 2).Unit, 0, 1)
end

function m.cframeRotationAxesFollowRoblox()
	local plain = CFrame.new(1, 2, 3)
	assertVector3Equal(plain.LookVector, 0, 0, -1)
	assertVector3Equal(plain.RightVector, 1, 0, 0)
	assertVector3Equal(plain.UpVector, 0, 1, 0)

	-- Turning a quarter left about Y looks down -X.
	local yaw = CFrame.fromOrientation(0, math.pi / 2, 0)
	assertVectorClose(yaw.LookVector, Vector3.new(-1, 0, 0), "yaw look")
	assertVectorClose(yaw.RightVector, Vector3.new(0, 0, -1), "yaw right")

	-- fromOrientation applies Y, then X, then Z; Angles applies X, then Y, then Z.
	local x, y, z = 0.3, 0.7, 0.2
	local cx, sx, cy, sy, cz, sz = math.cos(x), math.sin(x), math.cos(y), math.sin(y), math.cos(z), math.sin(z)
	local yxz = CFrame.fromEulerAnglesYXZ(x, y, z)
	assertVectorClose(yxz.LookVector, Vector3.new(-sy * cx, sx, -cy * cx), "YXZ look")
	assertVectorClose(yxz.RightVector, Vector3.new(cy * cz + sy * sx * sz, cx * sz, -sy * cz + cy * sx * sz), "YXZ right")
	assertVectorClose(CFrame.Angles(x, y, z).LookVector, Vector3.new(-sy, sx * cy, -cx * cy), "XYZ look")

	local lookAt = CFrame.lookAt(Vector3.new(0, 0, 0), Vector3.new(10, 0, 0))
	assertVectorClose(lookAt.LookVector, Vector3.new(1, 0, 0), "lookAt look")
	assertVectorClose(lookAt.RightVector, Vector3.new(0, 0, 1), "lookAt right")
	assertVectorClose(lookAt.UpVector, Vector3.new(0, 1, 0), "lookAt up")
end

function m.cframeObjectSpace()
	local origin = CFrame.new(10, 0, 0)
	assertVector3Equal(origin:PointToObjectSpace(Vector3.new(12, 1, 0)), 2, 1, 0)
	assertEqual(origin:ToObjectSpace(CFrame.new(10, 5, 0)), CFrame.new(0, 5, 0))

	-- A point in front of a CFrame is at negative Z in its space.
	local facingX = CFrame.lookAt(Vector3.zero, Vector3.new(1, 0, 0))
	assertVectorClose(facingX:PointToObjectSpace(Vector3.new(4, 0, 0)), Vector3.new(0, 0, -4), "in front")
end

function m.brickColorConstructorsAndEquality()
	assertEqual(BrickColor.new("Bright red"), BrickColor.Red())
	assertEqual(BrickColor.new(23), BrickColor.Blue())
	assertEqual(BrickColor.new("Unknown name"), BrickColor.new("Medium stone grey"))
	assertEqual(BrickColor.new(999999), BrickColor.new("Medium stone grey"))
	assertEqual(BrickColor.White().Color, Color3.fromRGB(242, 243, 243))
	assertEqual(tostring(BrickColor.Green()), "Dark green")
end

function m.brickColorPaletteClosestAndRandom()
	local closest = BrickColor.new(Color3.fromRGB(250, 10, 10))
	local paletteColor = BrickColor.palette(1)
	local randomColor = BrickColor.random()

	assertEqual(closest, BrickColor.new("Really red"))
	assert(paletteColor.Name ~= nil)
	assert(paletteColor.Number ~= nil)
	assert(randomColor.Name ~= nil)
	assertEqual(BrickColor.new(randomColor.Number), randomColor)
end

function m.randomDeterminismCloneAndRanges()
	local a = Random.new(12345)
	local b = Random.new(12345)
	local cloned = a:Clone()

	local firstA = a:NextNumber()
	local firstB = b:NextNumber()
	local firstClone = cloned:NextNumber()

	assertClose(firstA, firstB, 1e-12, "seeded next number")
	assertClose(firstA, firstClone, 1e-12, "cloned next number")

	local rangedNumber = a:NextNumber(10, 20)
	local rangedInteger = a:NextInteger(3, 7)

	assert(rangedNumber >= 10 and rangedNumber <= 20)
	assert(rangedInteger >= 3 and rangedInteger <= 7)
	assertEqual(Random.new(9):NextInteger(4, 4), 4)
	assertEqual(Random.new(9):NextNumber(2, 2), 2)
	assertEqual(tostring(Random.new(1)), "Random")
end

function m.randomUnitVectorAndShuffle()
	local rng = Random.new(6789)
	local unit = rng:NextUnitVector()
	local items = { "a", "b", "c", "d", "e" }
	local before = table.concat(items, "")

	assertClose(unit:Dot(unit), 1, 1e-9, "unit vector magnitude")

	rng:Shuffle(items)

	assertEqual(#items, 5)
	assert(table.concat(items, "") ~= before)

	table.sort(items)
	assertEqual(table.concat(items, ""), "abcde")
end

function m.instanceHierarchyAndLookup()
	local folder = Instance.new("Folder")
	local child = Instance.new("Part")
	local nested = Instance.new("ModuleScript")

	folder.Name = "Root"
	child.Name = "Child"
	child.Parent = folder
	nested.Name = "Nested"
	nested.Parent = child

	assertEqual(folder:FindFirstChild("Child"), child)
	assertEqual(folder.Child, child)
	assertEqual(child:GetFullName(), "Root.Child")
	assertEqual(nested:GetFullName(), "Root.Child.Nested")
	assert(child:IsA("Part"))
	assertEqual(#child:GetChildren(), 1)
	assertEqual(child:GetChildren()[1], nested)
end

function m.instanceRenameWaitAndDestroy()
	local env = createEnvironment({
		activePlayers = {},
	})
	local folder = env.Instance.new("Folder")
	local child = env.Instance.new("ModuleScript")

	folder.Name = "Container"
	child.Name = "BeforeRename"
	child.Parent = folder
	child.Name = "AfterRename"

	assert(folder:FindFirstChild("BeforeRename") == nil)
	assertEqual(folder:FindFirstChild("AfterRename"), child)

	local waited = nil
	local created = nil

	env.task.spawn(function()
		waited = folder:WaitForChild("AutoCreated", 1)
	end)

	env.task.defer(function()
		created = env.Instance.new("ModuleScript")
		created.Name = "AutoCreated"
		created.Parent = folder
	end)

	env.scheduler:flush()

	assertEqual(waited, created)
	assertEqual(waited.Name, "AutoCreated")
	assertEqual(waited.Parent, folder)
	assert(waited:IsA("ModuleScript"))

	child:Destroy()
	assert(folder:FindFirstChild("AfterRename") == nil)
	assert(child.Parent == nil)
	assertEqual(#child:GetChildren(), 0)
end

function m.instanceCloneCopiesHierarchyPropertiesAttributesAndTags()
	local env = createEnvironment({
		activePlayers = {},
	})
	local root = env.Instance.new("Folder")
	local part = env.Instance.new("Part")
	local value = env.Instance.new("NumberValue")

	root.Name = "Root"
	root:SetAttribute("Label", "Original")
	root:AddTag("Cloneable")

	part.Name = "Handle"
	part.Transparency = 0.25
	part.Position = Vector3.new(1, 2, 3)
	part.Parent = root

	value.Name = "Coins"
	value.Value = 7
	value.Parent = part

	local clone = root:Clone()
	local clonedPart = clone:FindFirstChild("Handle")
	local clonedValue = clonedPart and clonedPart:FindFirstChild("Coins")

	assert(clone ~= root)
	assertEqual(clone.ClassName, "Folder")
	assertEqual(clone.Name, "Root")
	assertEqual(clone.Parent, nil)
	assertEqual(clone:GetAttribute("Label"), "Original")
	assert(clone:HasTag("Cloneable"))

	assert(clonedPart ~= nil)
	assert(clonedPart ~= part)
	assertEqual(clonedPart.Parent, clone)
	assertEqual(clonedPart.Transparency, 0.25)
	assertEqual(clonedPart.Position, Vector3.new(1, 2, 3))

	assert(clonedValue ~= nil)
	assert(clonedValue ~= value)
	assertEqual(clonedValue.Parent, clonedPart)
	assertEqual(clonedValue.Value, 7)

	clonedPart.Name = "ClonedHandle"
	clonedValue.Value = 11
	clone:SetAttribute("Label", "Clone")

	assertEqual(part.Name, "Handle")
	assertEqual(value.Value, 7)
	assertEqual(root:GetAttribute("Label"), "Original")
	assert(root:FindFirstChild("ClonedHandle") == nil)
end


function m.cframeOperatorsKeepAndComposeRotation()
	local quarter = CFrame.Angles(0, math.pi / 2, 0)
	local placed = CFrame.new(1, 2, 3) * quarter

	-- A quarter turn about Y takes local -Z (forward) to world -X.
	assertVectorClose(placed.LookVector, Vector3.new(-1, 0, 0), "composed look")
	assertVectorClose(placed * Vector3.new(0, 0, -2), Vector3.new(-1, 2, 3), "point through rotation")
	assertVectorClose((placed + Vector3.new(0, 5, 0)).LookVector, Vector3.new(-1, 0, 0), "addition keeps rotation")
	assertVectorClose((placed * placed:Inverse()).Position, Vector3.zero, "inverse position")
	assertVectorClose((placed * placed:Inverse()).LookVector, Vector3.new(0, 0, -1), "inverse rotation")
	assertVectorClose(placed:ToObjectSpace(placed * CFrame.new(0, 0, -4)).Position, Vector3.new(0, 0, -4), "object space")
	assertVectorClose(placed:VectorToWorldSpace(Vector3.new(1, 0, 0)), Vector3.new(0, 0, -1), "vector to world")
	assertVectorClose(placed.Rotation.Position, Vector3.zero, "Rotation drops the position")
	assert(CFrame.new(1, 2, 3) ~= placed, "a rotated CFrame differs from an unrotated one")

	local axisAngle = CFrame.fromAxisAngle(Vector3.yAxis, math.pi / 2)
	assertVectorClose(axisAngle.LookVector, quarter.LookVector, "fromAxisAngle")
	local matrix = CFrame.fromMatrix(Vector3.zero, Vector3.new(0, 0, -1), Vector3.yAxis)
	assertVectorClose(matrix.LookVector, Vector3.new(-1, 0, 0), "fromMatrix")

	local _, yaw = CFrame.lookAt(Vector3.zero, Vector3.new(-1, 0, 0)):ToOrientation()
	assertClose(yaw, math.pi / 2, 1e-6, "lookAt yaw")
end

function m.partsAndModelsKeepRotationWhenMoved()
	local part = Instance.new("Part")
	part.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(1, 0, 0))
	part.Position = Vector3.new(0, 10, 0)
	assertVectorClose(part.CFrame.LookVector, Vector3.new(1, 0, 0), "moving keeps the facing")

	local model = Instance.new("Model")
	local root = Instance.new("Part", model)
	local arm = Instance.new("Part", model)
	arm.Position = Vector3.new(0, 0, -2)
	model.PrimaryPart = root

	model:PivotTo(CFrame.new(5, 0, 0) * CFrame.Angles(0, math.pi / 2, 0))
	assertVectorClose(arm.Position, Vector3.new(3, 0, 0), "the arm swings with the model")
end

function m.fontIsComparableData()
	local font = Font.new("rbxasset://fonts/families/GothamSSm.json", "Bold")

	assertEqual(font.Weight, "Bold")
	assertEqual(font.Style, "Normal")
	assertEqual(font, Font.fromName("GothamSSm", "Bold"))
	assertEqual(Font.fromEnum("Gotham").Family, "Gotham")
end

-- Code that builds params and passes them on reads Roblox's defaults: it excludes nothing until told to.
function m.spatialQueryParamsStartWithRobloxDefaults()
	local raycast = RaycastParams.new()
	local overlap = OverlapParams.new()

	assertEqual(raycast.FilterType, Enum.RaycastFilterType.Exclude)
	assertEqual(#raycast.FilterDescendantsInstances, 0)
	assertEqual(raycast.IgnoreWater, false)
	assertEqual(raycast.CollisionGroup, "Default")
	assertEqual(overlap.FilterType, Enum.RaycastFilterType.Exclude)
	assertEqual(overlap.MaxParts, 0)
	assertEqual(overlap.RespectCanCollide, false)
end

function m.spatialQueryParamsAddToFilterWithoutChangingTheOldArray()
	local params = RaycastParams.new()
	local first = Instance.new("Part")
	local second = Instance.new("Part")
	local third = Instance.new("Part")
	local original = { first }

	params.FilterDescendantsInstances = original
	params:AddToFilter(second)
	params:AddToFilter({ third })

	assertEqual(#params.FilterDescendantsInstances, 3)
	assertEqual(params.FilterDescendantsInstances[3], third)
	assertEqual(#original, 1)
end

function m.partsAreBlocksAndMeshPartsAreOnlyBaseParts()
	local block = Instance.new("Part")
	assertEqual(block.Shape, Enum.PartType.Block)

	local mesh = Instance.new("MeshPart")
	assert(mesh:IsA("BasePart"))
	assert(not mesh:IsA("Part"))
	assertEqual(mesh.MeshId, "")
	assertEqual(mesh.CanCollide, true)
end

function m.typeofNamesRobloxDatatypes()
	assertEqual(typeof(Vector3.new()), "Vector3")
	assertEqual(typeof(Vector2.new()), "Vector2")
	assertEqual(typeof(CFrame.new()), "CFrame")
	assertEqual(typeof(Color3.new(0, 0, 0)), "Color3")
	assertEqual(typeof(UDim2.new()), "UDim2")
	assertEqual(typeof(BrickColor.Red()), "BrickColor")
	assertEqual(typeof(Font.new("Arial")), "Font")
	assertEqual(typeof(RaycastParams.new()), "RaycastParams")
	assertEqual(typeof(OverlapParams.new()), "OverlapParams")
	assertEqual(typeof(Instance.new("Folder")), "Instance")
	assertEqual(typeof(Instance.new("Folder").Changed), "RBXScriptSignal")
	assertEqual(typeof({}), "table")
	assertEqual(typeof(1), "number")
end

return m
