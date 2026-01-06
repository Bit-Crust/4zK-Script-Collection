function HighGravityScript:StartScript()
	self.originalSceneAcc = SceneMan.Scene.GlobalAcc * 1;
	SceneMan.Scene.GlobalAcc = self.originalSceneAcc * 1.35;
end

function HighGravityScript:EndScript()
	SceneMan.Scene.GlobalAcc = self.originalSceneAcc;
end
