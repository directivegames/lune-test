-- Font as data: a family with a weight and style. Like the fake Enum, weights and styles are their names.

local Font = {}
Font.__index = Font

function Font.new(family: string, weight: string?, style: string?)
	return setmetatable({
		Family = family,
		Weight = weight or "Regular",
		Style = style or "Normal",
	}, Font)
end

function Font.fromName(name: string, weight: string?, style: string?)
	return Font.new(`rbxasset://fonts/families/{name}.json`, weight, style)
end

-- Roblox maps each Enum.Font to a family file and weight; here the family is the enum's name.
function Font.fromEnum(font: string)
	return Font.new(font)
end

function Font.__eq(a, b)
	return a.Family == b.Family and a.Weight == b.Weight and a.Style == b.Style
end

function Font.__tostring(self)
	return `Font \{ Family = {self.Family}, Weight = {self.Weight}, Style = {self.Style} }`
end

return Font
