-- Humanoid behaviour on top of the plain fake instance: health, state and accessories. There is no physics, so
-- state only changes through ChangeState and death.

local DEAD_STATE = "Dead"

local Humanoid = {
	signals = { "Died", "StateChanged" },
	methods = {},
}

function Humanoid.methods:GetState()
	return rawget(self, "_humanoidState") or "None"
end

function Humanoid.methods:ChangeState(state)
	local oldState = self:GetState()

	if oldState == state or not self:GetStateEnabled(state) then
		return
	end

	rawset(self, "_humanoidState", state)
	self.StateChanged:Fire(oldState, state)
end

function Humanoid.methods:SetStateEnabled(state, enabled: boolean)
	local enabledStates = rawget(self, "_humanoidStateEnabled")

	if enabledStates == nil then
		enabledStates = {}
		rawset(self, "_humanoidStateEnabled", enabledStates)
	end

	enabledStates[state] = enabled
end

function Humanoid.methods:GetStateEnabled(state): boolean
	local enabledStates = rawget(self, "_humanoidStateEnabled")
	return enabledStates == nil or enabledStates[state] ~= false
end

function Humanoid.methods:AddAccessory(accessory)
	assert(
		type(accessory) == "table" and accessory._isFakeRobloxInstance and accessory:IsA("Accoutrement"),
		"AddAccessory expects an Accessory"
	)
	assert(self.Parent ~= nil, "AddAccessory needs the Humanoid to be in a character")
	accessory.Parent = self.Parent
end

-- Health reaching zero kills the humanoid once: its state becomes Dead and Died fires.
function Humanoid.propertyChanged(self, propertyName: string, oldValue, newValue)
	if propertyName ~= "Health" or type(newValue) ~= "number" or newValue > 0 then
		return
	end

	if type(oldValue) == "number" and oldValue <= 0 then
		return
	end

	-- Disabling the Dead state keeps a humanoid alive at zero health, as in Roblox.
	if not self:GetStateEnabled(DEAD_STATE) then
		return
	end

	self:ChangeState(DEAD_STATE)
	self.Died:Fire()
end

return Humanoid
