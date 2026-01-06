function DiggerNerfScript:StartScript()
	self.nerfStrength = 0.8 -- between 0 and 1
end
function DiggerNerfScript:UpdateScript()
	for mo in MovableMan.Particles do
		if mo and mo.HitsMOs == true and mo.ClassName == "MOPixel" then
			-- find digger-related particles
			if
				math.random() < self.nerfStrength
				and string.find(mo.PresetName, "Particle")
				and string.find(mo.PresetName, "Digger")
			then
				ToMOPixel(mo).HitsMOs = false -- nerf the particle
			end
		end
	end
end
