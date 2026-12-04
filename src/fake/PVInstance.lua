-- Pivots for BasePart and Model. Like the CFrame fake, they move positions only.

local CFrame = require("./CFrame")

local PVInstance = {
	methods = {},
}

local function collectParts(self)
	local parts = if self:IsA("BasePart") then { self } else {}

	for _, descendant in ipairs(self:GetDescendants()) do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
		end
	end

	return parts
end

-- A model's pivot is its PrimaryPart's, or else its first part's (Roblox falls back to WorldPivot, the centre of
-- the model's bounding box when it was made).
function PVInstance.methods:GetPivot()
	if self:IsA("BasePart") then
		return self.CFrame
	end

	local primaryPart = self.PrimaryPart

	if primaryPart ~= nil then
		return primaryPart.CFrame
	end

	local parts = collectParts(self)

	if #parts > 0 then
		return parts[1].CFrame
	end

	return CFrame.identity
end

function PVInstance.methods:PivotTo(target)
	if self:IsA("BasePart") then
		self.CFrame = target
		return
	end

	local offset = target.Position - self:GetPivot().Position

	for _, part in ipairs(collectParts(self)) do
		part.CFrame = part.CFrame + offset
	end
end

return PVInstance
