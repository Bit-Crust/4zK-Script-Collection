function Create(self)
	self.lifeTimer = Timer()

	self.duration = 10000 --10 seconds
	self.range = 250
	self.fowsize = (SceneMan:GetUnseenResolution(self.Sharpness).X + SceneMan:GetUnseenResolution(self.Sharpness).Y)
		* 0.5
end

function Update(self)
	if self.lifeTimer:IsPastSimMS(1000) and not self.lifeTimer:IsPastSimMS(self.duration) then
		self:EnableEmission(true)
		local out = math.ceil(6 * self.range / self.fowsize)
		for i = 0, out do
			SceneMan:CastSeeRay(
				self.Sharpness,
				self.Pos,
				Vector(self.range, 0):RadRotate(6.283 * (i / out)),
				Vector(0, 0),
				50,
				self.fowsize * 0.51
			)
		end
	else
		self:EnableEmission(false)

		if self.lifeTimer:IsPastSimMS(self.duration) then
			self:GibThis()
		end
	end
end
