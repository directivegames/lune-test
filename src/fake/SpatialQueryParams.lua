-- RaycastParams and OverlapParams as data, with Roblox's defaults. Nothing casts rays or finds parts here: a test that
-- needs hits replaces workspace:Raycast or workspace:GetPartBoundsInBox and reads the params it is given.

local Enum = require("./Enum")

-- Like Roblox, appends one instance or an array of them, and stores a new array rather than changing the old one.
local function addToFilter(self, instances)
	local filter = table.clone(self.FilterDescendantsInstances)

	if rawget(instances, "_isFakeRobloxInstance") then
		table.insert(filter, instances)
	else
		for _, instance in ipairs(instances) do
			table.insert(filter, instance)
		end
	end

	self.FilterDescendantsInstances = filter
end

local RaycastParams = {}
RaycastParams.__index = RaycastParams
RaycastParams.AddToFilter = addToFilter

function RaycastParams.new()
	return setmetatable({
		FilterDescendantsInstances = {},
		FilterType = Enum.RaycastFilterType.Exclude,
		IgnoreWater = false,
		CollisionGroup = "Default",
		RespectCanCollide = false,
		BruteForceAllSlow = false,
	}, RaycastParams)
end

local OverlapParams = {}
OverlapParams.__index = OverlapParams
OverlapParams.AddToFilter = addToFilter

function OverlapParams.new()
	return setmetatable({
		FilterDescendantsInstances = {},
		FilterType = Enum.RaycastFilterType.Exclude,
		MaxParts = 0,
		CollisionGroup = "Default",
		RespectCanCollide = false,
		BruteForceAllSlow = false,
	}, OverlapParams)
end

return {
	RaycastParams = RaycastParams,
	OverlapParams = OverlapParams,
}
