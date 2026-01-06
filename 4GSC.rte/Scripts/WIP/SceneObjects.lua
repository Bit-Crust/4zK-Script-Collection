function SceneObjectsScript:StartScript()
	self.checkTimer = Timer()
	--The frequency of the checks can affect performance negatively
	self.checkTimer:SetSimTimeLimitMS(1000)
end
function SceneObjectsScript:UpdateScript()
	if self.checkTimer:IsPastSimTimeLimit() then
		self.checkTimer:Reset()
		--Create the list with a delay to ensure that objects get added correctly?
		if self.objects == nil then
			self.objects = {}
			--Add each MOSR object in the scene into our permanent list
			for mo in MovableMan.Particles do
				--Use the number value SceneObject to find the correct items
				if IsMOSRotating(mo) and ToMOSRotating(mo):NumberValueExists("SceneObject") then
					table.insert(self.objects, ToMOSRotating(mo))
				end
			end
		end
		--Add actor info into a temporary list and compare them to the objects in the scene
		local actors = {}
		for o = 1, #self.objects do
			if self.objects[o] and IsMOSRotating(self.objects[o]) then
				self.objects[o].HitsMOs = true
				self.objects[o].GetsHitByMOs = true
				self.objects[o].IgnoresTeamHits = true
				local bystander = {}
				for actor in MovableMan.Actors do
					if
						actor.PinStrength == 0
						and SceneMan:ShortestDistance(self.objects[o].Pos, actor.Pos, SceneMan.SceneWrapsX).Magnitude
							< (self.objects[o].Radius + actor.Radius + actor.Vel.Magnitude)
					then
						bystander[actor.Team] = true
						if #bystander > 1 then
							--Multiple teams in proximity! Disable collisions, move on to next object
							self.objects[o].Team = Activity.NOTEAM
							self.objects[o].HitsMOs = false
							self.objects[o].GetsHitByMOs = false
							break
						else
							self.objects[o].Team = actor.Team
						end
					end
				end
			else
				--The object has been destroyed! Remove it from our list
				self.objects[o] = nil
			end
		end
	end
end
