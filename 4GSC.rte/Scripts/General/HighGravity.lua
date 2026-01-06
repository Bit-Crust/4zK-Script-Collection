function HighGravityScript:StartScript()
	SceneMan.Scene.GlobalAcc = Vector(SceneMan.Scene.GlobalAcc.X, SceneMan.Scene.GlobalAcc.Y * 1.35);
end