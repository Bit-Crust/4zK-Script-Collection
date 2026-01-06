function FragmentScript:StartScript()
	-- turn lethal delay in MS
	self.delay = 30
	-- 1 frame = ~17MS
end
function FragmentScript:UpdateScript()
	for mo in MovableMan.Particles do
		if mo and mo.ClassName == "MOPixel" and string.find(mo.PresetName, "Grenade Fragment") then
			if math.random() < mo.Age / self.delay then
				ToMOPixel(mo).HitsMOs = true
			else
				ToMOPixel(mo).HitsMOs = false
			end
		end
	end
end
