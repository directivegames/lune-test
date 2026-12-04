local moduleCache = require("@src/runner/module_cache")
local paths = require("@src/runner/paths")

local m = {}

function m.loadGivesAFreshFunctionEachTime()
	local first = moduleCache.load("local state = {} return state", "@cache_fresh")
	local second = moduleCache.load("local state = {} return state", "@cache_fresh")

	-- Each sandbox runs its own copy, so module state is never shared.
	assert(first() ~= second())
end

function m.loadRecompilesAChangedSource()
	assert(moduleCache.load("return 1", "@cache_changed")() == 1)
	assert(moduleCache.load("return 2", "@cache_changed")() == 2)
end

function m.loadReportsSyntaxErrorsWithTheFileName()
	local chunk, err = moduleCache.load("local = 1", "@broken_module")

	assert(chunk == nil)
	assert(err:find("broken_module", 1, true) ~= nil, err)
end

function m.moduleTreeIsBuiltOncePerFolder()
	local root = paths.normalizeFilesystemPath("test/fixture-main/src/shared")
	local tree = moduleCache.moduleTree(root)

	assert(tree == moduleCache.moduleTree(root))
	assert(tree.children.SomeModule.className == "ModuleScript")
	assert(tree.children.UtilModule.children.ChildModule.className == "ModuleScript")
end

return m
