local Vector3 = require("./Vector3")

local CFrame = {}

-- A rotation is its three axes: RightVector, UpVector and the back vector (minus LookVector), the columns of the
-- rotation matrix. CFrames without one are unrotated.
local function rotationVector(self, key)
	local rotation = rawget(self, "_rotation")

	if key == "RightVector" then
		return if rotation then rotation[1] else Vector3.xAxis
	elseif key == "UpVector" then
		return if rotation then rotation[2] else Vector3.yAxis
	elseif key == "LookVector" then
		return if rotation then -rotation[3] else Vector3.new(0, 0, -1)
	end

	return nil
end

function CFrame.__index(self, key)
	return rotationVector(self, key) or CFrame[key]
end

local function axisRotation(axis: string, angle: number)
	local c, s = math.cos(angle), math.sin(angle)

	if axis == "X" then
		return { Vector3.new(1, 0, 0), Vector3.new(0, c, s), Vector3.new(0, -s, c) }
	elseif axis == "Y" then
		return { Vector3.new(c, 0, -s), Vector3.new(0, 1, 0), Vector3.new(s, 0, c) }
	end

	return { Vector3.new(c, s, 0), Vector3.new(-s, c, 0), Vector3.new(0, 0, 1) }
end

-- Multiplies rotations given as columns: (a * b) applies b, then a.
local function multiplyRotations(a, b)
	local result = {}

	for index, column in ipairs(b) do
		result[index] = a[1] * column.X + a[2] * column.Y + a[3] * column.Z
	end

	return result
end

local function rotated(order: string, x: number, y: number, z: number)
	local angles = { X = x, Y = y, Z = z }
	local rotation = axisRotation(order:sub(1, 1), angles[order:sub(1, 1)])

	for index = 2, 3 do
		local axis = order:sub(index, index)
		rotation = multiplyRotations(rotation, axisRotation(axis, angles[axis]))
	end

	local cf = CFrame.new(0, 0, 0)
	cf._angles = Vector3.new(x, y, z)
	cf._rotation = rotation
	return cf
end

function CFrame.new(x: any?, y: number?, z: number?)
	local position

	if type(x) == "table" and x.X ~= nil and x.Y ~= nil and x.Z ~= nil then
		position = x
	else
		position = Vector3.new(x or 0, y or 0, z or 0)
	end

	return setmetatable({
		Position = position,
		X = position.X,
		Y = position.Y,
		Z = position.Z,
	}, CFrame)
end

CFrame.identity = CFrame.new(0, 0, 0)

function CFrame.lookAt(position, target, up)
	local cf = CFrame.new(position)
	local look = (target - position).Unit
	local right = look:Cross(up or Vector3.yAxis).Unit
	cf._rotation = { right, right:Cross(look), -look }
	return cf
end

function CFrame.Angles(x: number, y: number, z: number)
	return rotated("XYZ", x, y, z)
end

function CFrame.fromEulerAnglesXYZ(x: number, y: number, z: number)
	return rotated("XYZ", x, y, z)
end

function CFrame.fromEulerAnglesYXZ(x: number, y: number, z: number)
	return rotated("YXZ", x, y, z)
end

function CFrame.fromOrientation(x: number, y: number, z: number)
	return rotated("YXZ", x, y, z)
end

function CFrame:ToOrientation()
	local angles = self._angles or Vector3.zero
	return angles.X, angles.Y, angles.Z
end

function CFrame:ToEulerAnglesXYZ()
	return self:ToOrientation()
end

function CFrame:Lerp(other, alpha: number)
	return CFrame.new(self.Position:Lerp(other.Position, alpha))
end

function CFrame:Inverse()
	return CFrame.new(-self.Position)
end

-- The point in this CFrame's space, using its rotation.
function CFrame:PointToObjectSpace(point)
	local offset = point - self.Position
	return Vector3.new(offset:Dot(self.RightVector), offset:Dot(self.UpVector), -offset:Dot(self.LookVector))
end

-- Like the operators, the result keeps only the position.
function CFrame:ToObjectSpace(other)
	return CFrame.new(self:PointToObjectSpace(other.Position))
end

function CFrame.__mul(a, b)
	if type(b) == "table" and b.Position ~= nil then
		return CFrame.new(a.Position + b.Position)
	end

	if type(b) == "table" and b.X ~= nil and b.Y ~= nil and b.Z ~= nil then
		return a.Position + b
	end

	error("Unsupported CFrame multiplication")
end

function CFrame.__add(a, b)
	return CFrame.new(a.Position + b)
end

function CFrame.__sub(a, b)
	return CFrame.new(a.Position - b)
end

function CFrame.__eq(a, b)
	return a.Position == b.Position
end

function CFrame.__tostring(self)
	return tostring(self.Position)
end

return CFrame
