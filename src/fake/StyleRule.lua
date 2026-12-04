-- StyleRule keeps its properties as data; there is no style engine to apply them.

local StyleRule = {
	methods = {},
}

local function getRuleProperties(self)
	local properties = rawget(self, "_styleProperties")

	if properties == nil then
		properties = {}
		rawset(self, "_styleProperties", properties)
	end

	return properties
end

function StyleRule.methods:SetProperty(name: string, value)
	getRuleProperties(self)[name] = value
end

function StyleRule.methods:SetProperties(properties)
	local ruleProperties = getRuleProperties(self)

	for name, value in pairs(properties) do
		ruleProperties[name] = value
	end
end

function StyleRule.methods:GetProperty(name: string)
	return getRuleProperties(self)[name]
end

function StyleRule.methods:GetProperties()
	return table.clone(getRuleProperties(self))
end

return StyleRule
