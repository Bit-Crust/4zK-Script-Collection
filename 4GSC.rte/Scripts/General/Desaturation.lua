function DesaturationScript:StartScript()
	FrameMan:LoadPalette("4GSC.rte/Sprites/palette_desaturated.bmp");
end
function DesaturationScript:EndScript()
	FrameMan:LoadPalette("Base.rte/palette.bmp");
end