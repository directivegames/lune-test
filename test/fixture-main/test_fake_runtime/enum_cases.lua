-- Verifies mutable Roblox enum tables through environment globals while preserving native item behavior.
-- These checks prevent fixture ordering from hiding missing enums or leaking modified enum values.
local m = {}

function m.datatypesDocsEnumExample()
	local material = Enum.Material.Slate
	assert(material.Name == "Slate")
	assert(material.Value == 800)
	assert(tostring(material) == "Enum.Material.Slate")
end

function m.datatypesDocsEnumMockExample()
	local env = createEnvironment()
	local other = createEnvironment()
	local original = other.globals.Enum.SortDirection.Descending

	env.globals.Enum.SortDirection.Descending = "mocked"
	assert(env.globals.Enum.SortDirection.Descending == "mocked")
	assert(other.globals.Enum.SortDirection.Descending == original)
end

function m.enumMocksAreIsolatedAcrossEnvironments()
	local first = createEnvironment()
	local second = createEnvironment()
	local originalDirection = first.globals.Enum.SortDirection.Descending

	assert(first.globals.Enum ~= second.globals.Enum)
	assert(first.globals.Enum.SortDirection ~= second.globals.Enum.SortDirection)

	first.globals.Enum.SortDirection.Descending = "mocked"
	first.globals.Enum.SortDirection.Ascending = nil
	first.globals.Enum.SortDirection.Custom = "custom"
	assert(first.globals.Enum.SortDirection.Descending == "mocked")
	assert(first.globals.Enum.SortDirection.Ascending == nil)
	assert(first.globals.Enum.SortDirection.Custom == "custom")
	assert(second.globals.Enum.SortDirection.Descending == originalDirection)
	assert(second.globals.Enum.SortDirection.Ascending ~= nil)
	assert(second.globals.Enum.SortDirection.Custom == nil)

	first.globals.Enum.SortDirection = { Descending = "replacement" }
	first.globals.Enum.Custom = { Example = "example" }
	first.globals.Enum.Material = nil
	assert(first.globals.Enum.SortDirection.Descending == "replacement")
	assert(first.globals.Enum.Custom.Example == "example")
	assert(first.globals.Enum.Material == nil)

	for _, env in ipairs({ second, createEnvironment() }) do
		assert(env.globals.Enum.SortDirection.Descending == originalDirection)
		assert(env.globals.Enum.Custom == nil)
		assert(env.globals.Enum.Material.Slate ~= nil)
	end
end

function m.materialEnumsAreAvailableInFreshEnvironmentGlobals()
	local env = createEnvironment()
	local material = Enum.Material.Slate
	assert(material == env.globals.Enum.Material.Slate)

	assert(typeof(material) == "EnumItem")
	assert(material.Name == "Slate")
	assert(material.Value == 800)
	-- EnumItem metadata remains native even though its environment's enum table is mutable.
	assert(material.EnumType.Slate == material)
	assert(tostring(material.EnumType) == "Enum.Material")
	assert(tostring(material) == "Enum.Material.Slate")
end

function m.enumMocksSurviveConfigureAndEnvironmentSwitches()
	local base = getEnvironment()
	local originalDirection = Enum.SortDirection.Descending
	local env = createEnvironment()
	local enums = env.globals.Enum

	enums.SortDirection.Descending = "mocked"
	env:configure({ isStudio = false })
	assert(env.globals.Enum == enums)
	assert(enums.SortDirection.Descending == "mocked")

	env:install()
	assert(Enum == enums)
	assert(Enum.SortDirection.Descending == "mocked")
	env:uninstall()
	assert(Enum == base.globals.Enum)
	assert(Enum.SortDirection.Descending == originalDirection)

	env:install()
	assert(Enum.SortDirection.Descending == "mocked")
	env:uninstall()
end

return m
