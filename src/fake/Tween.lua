-- TweenInfo as data with Roblox's defaults, and TweenService:Create. Nothing animates: Play sets every goal on the
-- instance at once and fires Completed, so code that waits for a tween goes on, and a test reads the end state.

local Enum = require("./Enum")
local Signal = require("./Signal")

local TweenInfo = {}
TweenInfo.__index = TweenInfo

function TweenInfo.new(
	time: number?,
	easingStyle: string?,
	easingDirection: string?,
	repeatCount: number?,
	reverses: boolean?,
	delayTime: number?
)
	return setmetatable({
		Time = time or 1,
		EasingStyle = easingStyle or Enum.EasingStyle.Quad,
		EasingDirection = easingDirection or Enum.EasingDirection.Out,
		RepeatCount = repeatCount or 0,
		Reverses = reverses or false,
		DelayTime = delayTime or 0,
	}, TweenInfo)
end

local TweenService = {}

function TweenService.install(service, signalRegistry)
	service.Create = function(_, instance, info, goals)
		local tween = {
			Instance = instance,
			TweenInfo = info,
			PlaybackState = Enum.PlaybackState.Begin,
			Completed = Signal.new("Tween.Completed", signalRegistry),
		}

		tween.Play = function(self)
			for property, value in pairs(goals) do
				self.Instance[property] = value
			end

			self.PlaybackState = Enum.PlaybackState.Completed
			self.Completed:Fire(Enum.PlaybackState.Completed)
		end
		tween.Pause = function(self)
			if self.PlaybackState ~= Enum.PlaybackState.Completed then
				self.PlaybackState = Enum.PlaybackState.Paused
			end
		end
		tween.Cancel = function(self)
			if self.PlaybackState ~= Enum.PlaybackState.Completed then
				self.PlaybackState = Enum.PlaybackState.Cancelled
				self.Completed:Fire(Enum.PlaybackState.Cancelled)
			end
		end
		tween.Destroy = function() end

		return tween
	end
end

return {
	TweenInfo = TweenInfo,
	TweenService = TweenService,
}
