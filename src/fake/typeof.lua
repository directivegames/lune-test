-- Roblox's typeof: the type name of fake datatypes and instances, which Lune's own typeof calls "table".

local BrickColor = require("./BrickColor")
local CFrame = require("./CFrame")
local Color3 = require("./Color3")
local Font = require("./Font")
local Signal = require("./Signal")
local SpatialQueryParams = require("./SpatialQueryParams")
local Tween = require("./Tween")
local UDim = require("./UDim")
local UDim2 = require("./UDim2")
local Vector2 = require("./Vector2")
local Vector3 = require("./Vector3")

local nativeTypeof = typeof

local typeNameByMetatable = {
	[BrickColor] = "BrickColor",
	[CFrame] = "CFrame",
	[Color3] = "Color3",
	[Font] = "Font",
	[SpatialQueryParams.OverlapParams] = "OverlapParams",
	[SpatialQueryParams.RaycastParams] = "RaycastParams",
	[Signal] = "RBXScriptSignal",
	[Signal.RBXScriptConnection] = "RBXScriptConnection",
	[Tween.TweenInfo] = "TweenInfo",
	[UDim] = "UDim",
	[UDim2] = "UDim2",
	[Vector2] = "Vector2",
	[Vector3] = "Vector3",
}

return function(value): string
	if type(value) == "table" then
		if rawget(value, "_isFakeRobloxInstance") then
			return "Instance"
		end

		local typeName = typeNameByMetatable[getmetatable(value)]

		if typeName ~= nil then
			return typeName
		end
	end

	return nativeTypeof(value)
end
