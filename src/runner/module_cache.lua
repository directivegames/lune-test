-- Work that every sandbox in one run would otherwise repeat. Each test case gets a fresh sandbox, which mounts the
-- same folders and loads the same modules again, so the runner keeps, for the whole run:
--
-- - the module tree of each mounted folder (one directory walk per folder);
-- - the bytecode of each module source (one compile per source).
--
-- Each sandbox still runs every module itself, so no module state is shared between cases.

local fs = require("@lune/fs")
local luau = require("@lune/luau")

local paths = require("./paths")

local moduleCache = {}

local moduleTrees = {}
local compiledSources = {}

local function buildModuleTree(moduleRoot: string)
	local tree = {
		children = {},
	}

	if not fs.isDir(moduleRoot) then
		return tree
	end

	for _, entryName in ipairs(fs.readDir(moduleRoot)) do
		local entryPath = paths.normalizeFilesystemPath(paths.pathJoin(moduleRoot, entryName))
		local moduleName = entryName:gsub("%.luau?$", "")

		if moduleName == "init" and fs.isFile(entryPath) then
			tree.className = "ModuleScript"
		else
			local childTree = tree.children[moduleName]

			if childTree == nil then
				childTree = {
					children = {},
				}
				tree.children[moduleName] = childTree
			end

			if fs.isDir(entryPath) then
				local nestedTree = buildModuleTree(entryPath)
				childTree.className = nestedTree.className or "Folder"
				childTree.children = nestedTree.children
			elseif fs.isFile(entryPath) and entryName:match("%.luau?$") then
				childTree.className = "ModuleScript"
			end
		end
	end

	return tree
end

-- The tree of modules under a mounted folder: { className, children = { [name]: tree } }. Shared between
-- sandboxes, so it must not be changed.
function moduleCache.moduleTree(moduleRoot: string)
	local tree = moduleTrees[moduleRoot]

	if tree == nil then
		tree = buildModuleTree(moduleRoot)
		moduleTrees[moduleRoot] = tree
	end

	return tree
end

-- Compiles a module's source into a new function, reusing the bytecode while the source is unchanged. Returns nil
-- and the error on a syntax error, as loadstring does.
function moduleCache.load(source: string, chunkName: string)
	local cached = compiledSources[chunkName]

	if cached == nil or cached.source ~= source then
		local ok, bytecodeOrError = pcall(luau.compile, source)

		-- loadstring's error names the file, which luau.compile's doesn't. Lune's loadstring throws it.
		if not ok then
			local loaded, chunkOrError, loadError = pcall(loadstring, source, chunkName)
			return nil, tostring(if loaded then loadError else chunkOrError)
		end

		cached = {
			source = source,
			bytecode = bytecodeOrError,
		}
		compiledSources[chunkName] = cached
	end

	return luau.load(cached.bytecode, {
		debugName = chunkName,
	})
end

return moduleCache
