function Update(self)
	PrimitiveMan:DrawTextPrimitive(self.Pos + Vector(0, -9), self.PresetName, true, 1);
	self.Pos = self.Pos + self.Vel;
end