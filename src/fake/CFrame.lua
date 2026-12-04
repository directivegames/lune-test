local Vector3 = require("./Vector3")

-- A CFrame is a position and a rotation. The rotation is stored as its three axes: RightVector, UpVector and the
-- back vector (minus LookVector), the columns of the rotation matrix. A CFrame without one is unrotated.
local CFrame = {}

local IDENTITY_ROTATION = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }

local function rotationOf(cf)
	return rawget(cf, "_rotation") or IDENTITY_ROTATION
end

local function rotate(rotation, vector)
	return rotation[1] * vector.X + rotation[2] * vector.Y + rotation[3] * vector.Z
end

local function unrotate(rotation, vector)
	return Vector3.new(vector:Dot(rotation[1]), vector:Dot(rotation[2]), vector:Dot(rotation[3]))
end

-- (a * b) applies b, then a.
local function multiplyRotations(a, b)
	return { rotate(a, b[1]), rotate(a, b[2]), rotate(a, b[3]) }
end

local function transpose(rotation)
	return {
		Vector3.new(rotation[1].X, rotation[2].X, rotation[3].X),
		Vector3.new(rotation[1].Y, rotation[2].Y, rotation[3].Y),
		Vector3.new(rotation[1].Z, rotation[2].Z, rotation[3].Z),
	}
end

local function make(position, rotation)
	local cf = setmetatable({
		Position = position,
		X = position.X,
		Y = position.Y,
		Z = position.Z,
	}, CFrame)

	if rotation ~= nil and rotation ~= IDENTITY_ROTATION then
		cf._rotation = rotation
	end

	return cf
end

function CFrame.__index(self, key)
	if key == "RightVector" or key == "XVector" then
		return rotationOf(self)[1]
	elseif key == "UpVector" or key == "YVector" then
		return rotationOf(self)[2]
	elseif key == "LookVector" then
		return -rotationOf(self)[3]
	elseif key == "ZVector" then
		return rotationOf(self)[3]
	elseif key == "Rotation" then
		return make(Vector3.zero, rawget(self, "_rotation"))
	end

	return CFrame[key]
end

function CFrame.new(x: any?, y: number?, z: number?)
	if type(x) == "table" and x.X ~= nil and x.Y ~= nil and x.Z ~= nil then
		return make(x)
	end

	return make(Vector3.new(x or 0, y or 0, z or 0))
end

CFrame.identity = CFrame.new(0, 0, 0)

function CFrame.fromMatrix(position, vX, vY, vZ)
	return make(position, { vX, vY, vZ or vX:Cross(vY) })
end

function CFrame.lookAt(position, target, up)
	local look = (target - position).Unit
	local right = look:Cross(up or Vector3.yAxis)

	-- Looking straight along the up vector: Roblox picks a right vector across it.
	if right.Magnitude < 1e-9 then
		right = look:Cross(Vector3.zAxis)
	end

	right = right.Unit
	return make(position, { right, right:Cross(look), -look })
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

local function rotated(order: string, x: number, y: number, z: number)
	local angles = { X = x, Y = y, Z = z }
	local rotation = axisRotation(order:sub(1, 1), angles[order:sub(1, 1)])

	for index = 2, 3 do
		local axis = order:sub(index, index)
		rotation = multiplyRotations(rotation, axisRotation(axis, angles[axis]))
	end

	local cf = make(Vector3.zero, rotation)
	cf._angles = Vector3.new(x, y, z)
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

-- Rodrigues' rotation formula, applied to each basis axis.
function CFrame.fromAxisAngle(axis, angle: number)
	local unit = axis.Unit
	local c, s = math.cos(angle), math.sin(angle)

	local function turn(vector)
		return vector * c + unit:Cross(vector) * s + unit * (unit:Dot(vector) * (1 - c))
	end

	return make(Vector3.zero, { turn(Vector3.xAxis), turn(Vector3.yAxis), turn(Vector3.zAxis) })
end

-- The angles a constructor was given, or else the YXZ angles of the rotation.
function CFrame:ToOrientation()
	local angles = rawget(self, "_angles")

	if angles ~= nil then
		return angles.X, angles.Y, angles.Z
	end

	local rotation = rotationOf(self)
	local back = rotation[3]
	return math.asin(math.clamp(-back.Y, -1, 1)), math.atan2(back.X, back.Z), math.atan2(rotation[1].Y, rotation[2].Y)
end

-- The angles a constructor was given, or else the XYZ angles of the rotation.
function CFrame:ToEulerAnglesXYZ()
	local angles = rawget(self, "_angles")

	if angles ~= nil then
		return angles.X, angles.Y, angles.Z
	end

	local rotation = rotationOf(self)
	local back = rotation[3]
	return math.atan2(-back.Y, back.Z), math.asin(math.clamp(back.X, -1, 1)), math.atan2(-rotation[2].X, rotation[1].X)
end

-- Moves the position; the rotation is not interpolated, and is this CFrame's until alpha reaches 1.
function CFrame:Lerp(other, alpha: number)
	local rotation = if alpha >= 1 then rawget(other, "_rotation") else rawget(self, "_rotation")
	return make(self.Position:Lerp(other.Position, alpha), rotation)
end

function CFrame:Inverse()
	local inverse = transpose(rotationOf(self))
	return make(-rotate(inverse, self.Position), inverse)
end

function CFrame:PointToWorldSpace(point)
	return self.Position + rotate(rotationOf(self), point)
end

function CFrame:PointToObjectSpace(point)
	return unrotate(rotationOf(self), point - self.Position)
end

function CFrame:VectorToWorldSpace(vector)
	return rotate(rotationOf(self), vector)
end

function CFrame:VectorToObjectSpace(vector)
	return unrotate(rotationOf(self), vector)
end

function CFrame:ToWorldSpace(other)
	return self * other
end

function CFrame:ToObjectSpace(other)
	return self:Inverse() * other
end

function CFrame.__mul(a, b)
	if getmetatable(b) == CFrame then
		local rotationA, rotationB = rawget(a, "_rotation"), rawget(b, "_rotation")
		local rotation = if rotationA == nil
			then rotationB
			elseif rotationB == nil then rotationA
			else multiplyRotations(rotationA, rotationB)

		return make(a:PointToWorldSpace(b.Position), rotation)
	end

	if type(b) == "table" and b.X ~= nil and b.Y ~= nil and b.Z ~= nil then
		return a:PointToWorldSpace(b)
	end

	error("Unsupported CFrame multiplication")
end

function CFrame.__add(a, b)
	return make(a.Position + b, rawget(a, "_rotation"))
end

function CFrame.__sub(a, b)
	return make(a.Position - b, rawget(a, "_rotation"))
end

function CFrame.__eq(a, b)
	if a.Position ~= b.Position then
		return false
	end

	local rotationA, rotationB = rotationOf(a), rotationOf(b)

	for index = 1, 3 do
		if rotationA[index] ~= rotationB[index] then
			return false
		end
	end

	return true
end

function CFrame.__tostring(self)
	return tostring(self.Position)
end

return CFrame
