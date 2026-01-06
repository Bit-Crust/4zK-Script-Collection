function GrappleGunScript:StartScript()
	self.grapple = {}
	self.fireVel = 40

	self.activity = ToGameActivity(ActivityMan:GetActivity())
end
function GrappleGunScript:UpdateScript()
	for player = Activity.PLAYER_1, Activity.MAXPLAYERCOUNT - 1 do
		if self.activity:PlayerActive(player) and self.activity:PlayerHuman(player) then
			local actor = self.activity:GetControlledActor(player)
			if actor then
				local controller = actor:GetController()
				if self.grapple[actor.ID] == nil then
					if controller:IsState(Controller.BODY_CROUCH) then
						self.grapple[actor.ID] = CreateMOSRotating("Global Grapple Gun Claw")
						self.grapple[actor.ID].Pos = actor.Pos
						self.grapple[actor.ID].Team = actor.Team
						self.grapple[actor.ID].IgnoresTeamHits = true
						self.grapple[actor.ID].Vel = (actor.Vel * 0.5)
							+ Vector(self.fireVel, 0):RadRotate(actor:GetAimAngle(true))
						self.grapple[actor.ID]:SetNumberValue("Global Grapple", actor.ID)
						MovableMan:AddParticle(self.grapple[actor.ID])
					end
				elseif
					actor:GetController():IsState(Controller.BODY_JUMPSTART)
					or not MovableMan:ValidMO(self.grapple[actor.ID])
				then
					self.grapple[actor.ID]:RemoveNumberValue("Global Grapple")
					self.grapple[actor.ID] = nil
				end
			end
		end
	end
end
