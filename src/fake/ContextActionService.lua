-- ContextActionService's binding methods. Nothing presses keys, so a bound callback never runs by itself: the service
-- records what is bound, and a test that needs to press a key replaces BindAction or BindActionAtPriority to capture
-- the callback. Methods are functions on the service, like UserInputService's, so a test can replace them.

local Enum = require("./Enum")

local ContextActionService = {}

function ContextActionService.install(service)
	local bound = {}
	local nextStackOrder = 0

	local function bind(name: string, createTouchButton: boolean, priorityLevel: number, inputTypes)
		bound[name] = {
			createTouchButton = createTouchButton,
			inputTypes = inputTypes,
			priorityLevel = priorityLevel,
			stackOrder = nextStackOrder,
		}
		nextStackOrder += 1
	end

	-- Roblox reports a copy, without the callback.
	local function info(name: string)
		local action = bound[name]

		if action == nil then
			return {}
		end

		local copy = table.clone(action)
		copy.inputTypes = table.clone(action.inputTypes)
		return copy
	end

	service.BindAction = function(_, name: string, _callback, createTouchButton: boolean, ...)
		bind(name, createTouchButton, Enum.ContextActionPriority.Default.Value, { ... })
	end
	service.BindActionAtPriority = function(_, name: string, _callback, createTouchButton: boolean, priority: number, ...)
		bind(name, createTouchButton, priority, { ... })
	end
	service.UnbindAction = function(_, name: string)
		bound[name] = nil
	end
	service.UnbindAllActions = function()
		table.clear(bound)
	end
	service.GetBoundActionInfo = function(_, name: string)
		return info(name)
	end
	service.GetAllBoundActionInfo = function()
		local all = {}

		for name in pairs(bound) do
			all[name] = info(name)
		end

		return all
	end
end

return ContextActionService
