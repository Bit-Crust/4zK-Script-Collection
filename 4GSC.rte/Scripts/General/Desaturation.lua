function DesaturationScript:StartScript()
	FrameMan:LoadPalette("Mods/4GSC.rte/Sprites/palette_desaturated.bmp")
end
function DesaturationScript:EndScript()
	FrameMan:LoadPalette("Data/Base.rte/palette.bmp")
end
