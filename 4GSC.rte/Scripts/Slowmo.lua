function SlowmoScript:StartScript()
	self.slowmoRatio = 0.5;
	self.slowmoKey = Key.X;
end
function SlowmoScript:UpdateScript()
	if UInputMan:KeyPressed(self.slowmoKey) then
		if TimerMan.TimeScale ~= 1 then
			TimerMan.TimeScale = 1;
		else
			TimerMan.TimeScale = self.slowmoRatio;
		end
	end
end