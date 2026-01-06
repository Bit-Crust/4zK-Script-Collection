do
	local defaultPos = Vector(0, 0);

	local widthCaches = {
		[true] = {},
		[false] = {},
	};

	local fontIcons = {
		[242] = "Mods/VoidWanderers.rte/UI/Letters/242.png",
		[243] = "Mods/VoidWanderers.rte/UI/Letters/243.png",
		[244] = "Mods/VoidWanderers.rte/UI/Letters/244.png",
	};

	local fontGlows = {
		[244] = "Mods/VoidWanderers.rte/UI/Letters/244G.png",
	};
	
	-----------------------------------------------------------------------
	-- Return size of string in pixels
	-----------------------------------------------------------------------
	function CFGetStringPixelWidth(str, width, smallFont)
		smallFont = smallFont or false;
		width = width or math.huge;

		local fontCache = widthCaches[smallFont];
		local totalX = 0;
		local length = #str;
		for i = 1, #str do
			local ch = str:sub(i, i);
			local w = fontCache[ch:byte()];

			if not w then
				if ch ~= "\t" then
					w = FrameMan:CalculateTextWidth(ch, smallFont);
					fontCache[ch:byte()] = w;
				else
					w = 13;
					fontCache[ch:byte()] = w;
				end
			end

			totalX = totalX + w;

			if totalX > width then
				break;
			end
		end

		return totalX;
	end
	-----------------------------------------------------------------------
	-- Split a string for display
	-----------------------------------------------------------------------
	function CFSplitStringToFitWidth(str, width, smallFont)
		smallFont = smallFont or false;

		local fontCache = widthCaches[smallFont];
		local totalX = 0;
		local string = "";
		local lastIndex = 0;
		local lastWhiteSpace;
		local lastWhiteIndex;
		local lastLine = 1;
		local length = #str;
		local offsets = {};

		for i = 1, length do
			local ch = str:sub(i, i);
			local w = fontCache[ch:byte()];

			if not w then
				if ch ~= "\t" then
					w = FrameMan:CalculateTextWidth(ch, smallFont);
					fontCache[ch:byte()] = w;
				else
					w = 13;
					fontCache[ch:byte()] = w;
				end
			end

			totalX = totalX + w;

			local isNewLine = ch == "\n";
			local isWhiteSpace = isNewLine or ch == "\t" or ch == " ";
			local isLastChar = i == length;
			local isWidthExceeded = totalX > width;

			if isWhiteSpace and not isWidthExceeded then
				lastWhiteIndex = i;
			end

			if (isWhiteSpace or (isWidthExceeded and lastWhiteIndex)) and (isWidthExceeded or isNewLine) or isLastChar then
				local endLine = isLastChar and i or (lastWhiteIndex and lastWhiteIndex or i);
				string = string .. str:sub(lastLine, endLine) .. (not (isLastChar or isNewLine) and "\n" or "");
				lastLine = lastWhiteIndex and (lastWhiteIndex + 1) or (i + 1);
				lastWhiteIndex = nil;
				totalX = FrameMan:CalculateTextWidth(str:sub(endLine + 1, i), smallFont);
			end
		end

		return string;
	end
	-----------------------------------------------------------------------
	-- Draw string on screen at speicified pos not wider that width and not higher than height
	-----------------------------------------------------------------------
	function CFDrawString(str, pos, width, height, smallFont, lineOffset, halignment, valignment, rotation, player)
		str = str or (error("You forgot the valid string!!!", 2));
		pos = pos or defaultPos;
		width = width or math.huge;
		height = height or math.huge;
		smallFont = smallFont or false;
		lineOffset = lineOffset or (smallFont and 9 or 11);
		halignment = halignment or 0;
		valignment = valignment or 0;
		rotation = rotation or 0;
		player = player or Activity.PLAYER_NONE;

		local fontCache = widthCaches[smallFont];
		local totalX = 0;
		local totalY = 0;
		local lineString = "";
		local lastIndex = 0;
		local length = #str;
		local offsets = {};
		local lines = {};
		local lineWidths = {};
		local icons = {};
		local iconOffsets = {};
		local iconFromLine = {};

		for i = 1, length do
			local ch = str:sub(i, i);
			local byte = ch:byte();
			local w = fontCache[byte];

			if not w then
				if byte >= 242 and byte < 255 then
					w = 8;
					table.insert(icons, ch:byte());
					table.insert(iconOffsets, Vector(totalX + 4, totalY + 7));
					table.insert(iconFromLine, #lines + 1);
					ch = "   ";
				elseif ch == "\t" then
					w = 15;
					ch = "     ";
					fontCache[ch:byte()] = w;
				else
					w = FrameMan:CalculateTextWidth(ch, smallFont);
					fontCache[ch:byte()] = w;
				end
			end

			local newLine = ch == "\n";
			local drawFlag = newLine or totalX + w > width;

			if not drawFlag then
				lineString = lineString .. ch;
				lastIndex = i;
				totalX = totalX + w;
			end

			if i == length or drawFlag then
				table.insert(offsets, Vector(0, totalY));
				table.insert(lines, lineString);
				table.insert(lineWidths, totalX);

				if i ~= length and totalY + lineOffset * 2 <= height then
					totalY = totalY + lineOffset;

					if not newLine then
						totalX = w;
						lineString = ch;
					else
						totalX = 0;
						lineString = "";
					end
				else
					break;
				end
			end
		end

		-- Offset has to be adjusted by both the number of lines and a constant 4
		local alignmentOffset = Vector(0, -(lineOffset * (#lines)) * valignment / 2);

		for i, line in ipairs(lines) do
			local offset = offsets[i] + alignmentOffset;
			PrimitiveMan:DrawTextPrimitive(player, pos + offset:RadRotate(rotation) - Vector(0, lineOffset / 2):RadRotate(rotation * 0) + Vector(0, lineOffset / 2):RadRotate(rotation), line, smallFont, halignment, rotation);
		end
		
		for i, icon in ipairs(icons) do
			local offset = Vector(iconOffsets[i].X - lineWidths[iconFromLine[i]] * halignment / 2, iconOffsets[i].Y) + alignmentOffset;

			if fontIcons[icon] then
				PrimitiveMan:DrawBitmapPrimitive(player, pos + offset:RadRotate(rotation) * 0, CF.FontIcons[icon], rotation, false, false);
			elseif fontGlows[icon] then
				PrimitiveMan:DrawBitmapPrimitive(player, pos + offset:RadRotate(rotation), CF.FontGlows[icon], rotation, false, false);
			end
		end

		return Vector(0, totalY + lineOffset), str:sub(lastIndex + 1, -1);
	end
end

function Gold4KillsScript:StartScript()
	self.killClaimRange = 100 + FrameMan.PlayerScreenWidth * 0.5;
	self.color = 122;
	self.cashSound = CreateSoundContainer("Cash Money", "4GSC.rte");
	self.activity = ActivityMan:GetActivity();
	self.lastLiveTable = {};
	self.playerCombos = {};

	self.goldCodes = {
		{ "\213", true },
		{ "\213", false },
		{ "\198", false }
	};
end

function Gold4KillsScript:UpdateScript()
	local activity = self.activity;
	
	for player = Activity.PLAYER_NONE + 1, Activity.MAXPLAYERCOUNT - 1 do
		if activity:PlayerHuman(player) and activity:PlayerActive(player) then
			if not self.playerCombos[player] then
				self.playerCombos[player] = {
					comboTimer = Timer(10000),
					killsThisCombo = {},
					goldBauble = {
						yOffset = 56,
						ySpeed = 0,
						rotAngle = 0,
						rotVelocity = 0,
						goldValue = 0,
					},
					oldGold = {},
					oldBauble = nil,
				};
			end
		else
			self.playerCombos[player] = nil;
		end
	end

	local killTable = {};
	local liveTable = {};

	for actor in MovableMan.Actors do
		if not IsADoor(actor) then
			if not actor:NumberValueExists("Gold4KillsScript") then
				if actor.Status == Actor.DYING then
					table.insert(killTable, {
						team = actor.Team,
						viewPoint = actor.ViewPoint,
						goldValue = actor:GetGoldValue(0, 1, 1),
						id = actor.UniqueID,
					});

					actor:SetNumberValue("Gold4KillsScript", 1);
				else
					table.insert(liveTable, {
						team = actor.Team,
						viewPoint = actor.ViewPoint,
						goldValue = actor:GetGoldValue(0, 1, 1),
						id = actor.UniqueID,
					});
				end
			end
		end
	end
	
	for i, liver in ipairs(self.lastLiveTable) do
		local liveActor = MovableMan:FindObjectByUniqueID(liver.id);	

		if not liveActor then
			table.insert(killTable, liver);
		end
	end

	self.lastLiveTable = liveTable;

	for i, kill in ipairs(killTable) do
		local vec = Vector();
		local killer = MovableMan:GetClosestEnemyActor(kill.team, kill.viewPoint, self.killClaimRange, vec);

		if killer and not IsADoor(killer) and killer.Team ~= -1 then
			local gold = kill.goldValue;
			local player = killer:GetController().Player;
			local screen = activity:ScreenOfPlayer(player);

			if screen ~= Activity.PLAYER_NONE then
				local playerCombo = self.playerCombos[player];

				table.insert(playerCombo.killsThisCombo, {
					goldValue = math.floor(kill.goldValue * RangeRand(0.9, 1.1)),
					yOffset = 0,
					ySpeed = 0,
					rotAngle = 0,
					rotVelocity = 0,
					visible = true,
				});

				playerCombo.comboTimer:Reset();
			else
				self.cashSound:Play(killer.Pos);
				activity:SetTeamFunds(activity:GetTeamFunds(killer.Team) + gold, killer.Team);
			end
		end
	end

	local primitivesThisFrame = {};
	
	for player = Activity.PLAYER_NONE + 1, Activity.MAXPLAYERCOUNT - 1 do
		local playerCombo = self.playerCombos[player];

		if playerCombo then
			local killsThisCombo = playerCombo.killsThisCombo;
			local bauble = playerCombo.goldBauble;
			local oldGold = playerCombo.oldGold;
			local screen = activity:ScreenOfPlayer(player);
			local screenOffset = CameraMan:GetOffset(screen);
			local team = activity:GetTeamOfPlayer(player);
			local currentFundsString = tostring(math.floor(self.activity:GetTeamFunds(team)));

			if #killsThisCombo > 0 then
				local comboTimer = playerCombo.comboTimer;
				local timeLeft = 1 - comboTimer.SimTimeLimitProgress;
				local playerActor = activity:GetControlledActor(player);
				local comboLost = timeLeft <= 0 or not (playerActor and MovableMan:ValidMO(playerActor) and playerActor:IsPlayerControlled());

				if comboLost then
					playerCombo.killsThisCombo = {};
					playerCombo.goldBauble = {
						yOffset = 56,
						ySpeed = 0,
						rotAngle = 0,
						rotVelocity = 0,
						goldValue = 0,
					};
				
					for i, kill in ipairs(killsThisCombo) do
						table.insert(oldGold, kill);
					end

					playerCombo.oldBauble = bauble;
				else
					local removals = 0;
				
					for i = #killsThisCombo, 1, -1 do
						local kill = killsThisCombo[i - removals];

						if kill then
							local yTarget = (#killsThisCombo - i) * 11;
							kill.ySpeed = kill.ySpeed * 0.99 + 0.01 * math.max(-1, math.min(1, yTarget - kill.yOffset));
							kill.yOffset = kill.yOffset + kill.ySpeed;

							local yOffset = kill.yOffset;
							local gold = kill.goldValue;
							kill.rotVelocity = kill.rotVelocity * 0.99 + 0.01 * math.max(-1, math.min(1, - kill.ySpeed));
							kill.rotAngle = (kill.rotAngle + 0.001 + kill.rotVelocity) % (math.pi * 2);

							if yOffset > bauble.yOffset then
								bauble.rotVelocity = bauble.rotVelocity + gold / 100;
								bauble.goldValue = bauble.goldValue + gold;
								table.remove(killsThisCombo, i - removals);
								removals = removals + 1;
							else
								local digits = 1 + math.max(0, math.floor(math.log10(math.abs(gold))));
								local number = tostring(gold);
								local pos = screenOffset + Vector(59, 18);
								local textOffset = CFGetStringPixelWidth(currentFundsString, nil, false) - CFGetStringPixelWidth(number, nil, true);
								CFDrawString("+" .. number .. " oz", pos + Vector(textOffset, yOffset), nil, nil, true, nil, 0, 0, 0, screen);
								local pos = screenOffset + Vector(20, 18);
								CFDrawString("\213", pos + Vector(0, yOffset), 100, 12, true, nil, 1, 1, kill.rotAngle, screen);
							end
						else
							break;
						end
					end
					
					local gold = bauble.goldValue;

					if gold > 0 then
						bauble.rotVelocity = bauble.rotVelocity * 0.99;
						bauble.rotAngle = (bauble.rotAngle + bauble.rotVelocity) % (math.pi * 2);
						local yOffset = bauble.yOffset;
						local digits = 1 + math.max(0, math.floor(math.log10(math.abs(gold))));
						local number = tostring(gold);
						local pos = screenOffset + Vector(57, 18);
						local textOffset = CFGetStringPixelWidth(currentFundsString, nil, false) - CFGetStringPixelWidth(number, nil, false);
						CFDrawString("+" .. number .. " oz", pos + Vector(textOffset, yOffset), nil, nil, false, nil, 0, 0, 0, screen);
						local pos = screenOffset + Vector(20, 18);
						local baubleIcon = self.goldCodes[gold > 300 and 3 or 2];
						CFDrawString(baubleIcon[1], pos + Vector(0, yOffset), 100, 12, baubleIcon[2], nil, 1, 1, bauble.rotAngle, screen);
					end
					
					local playerActorPos = playerActor.Pos * 1;
					local playerActorRadius = playerActor.Radius + math.sqrt(playerActor.Diameter);
					table.insert(primitivesThisFrame, ArcPrimitive(screen, playerActorPos, 45, 45 + 270 * timeLeft, playerActorRadius, 3, self.color));
				end
			end

			local oldBauble = playerCombo.oldBauble;

			if oldBauble then
				local removals = 0;
				
				for i = #oldGold, 1, -1 do
					local kill = oldGold[i - removals];

					if kill then
						local yTarget = (#oldGold - i) * 11;
						kill.ySpeed = kill.ySpeed * 0.99 + 0.01 * math.max(-1, math.min(1, yTarget - kill.yOffset));
						kill.yOffset = kill.yOffset + kill.ySpeed;

						local yOffset = kill.yOffset;
						local gold = kill.goldValue;
						kill.rotVelocity = kill.rotVelocity * 0.99 + 0.01 * math.max(-1, math.min(1, - kill.ySpeed));
						kill.rotAngle = kill.rotAngle + kill.rotVelocity;

						if yOffset > oldBauble.yOffset then
							oldBauble.rotVelocity = oldBauble.rotVelocity + gold / 100;
							oldBauble.goldValue = oldBauble.goldValue + gold;
							table.remove(oldGold, i - removals);
							removals = removals + 1;
						else
							local digits = 1 + math.max(0, math.floor(math.log10(math.abs(gold))));
							local number = tostring(gold);
							local pos = screenOffset + Vector(59, 18);
							local textOffset = CFGetStringPixelWidth(currentFundsString, nil, false) - CFGetStringPixelWidth(number, nil, true);
							CFDrawString("+" .. number .. " oz", pos + Vector(textOffset, yOffset), nil, nil, true, nil, 0, 0, 0, screen);
							local pos = screenOffset + Vector(20, 18);
							local goldNode = self.goldCodes[1];
							CFDrawString(goldNode[1], pos + Vector(0, yOffset), 100, 12, goldNode[2], nil, 1, 1, kill.rotAngle, screen);
						end
					else
						break;
					end
				end
					
				local gold = oldBauble.goldValue;
				local yTarget = -11;
				oldBauble.ySpeed = oldBauble.ySpeed * 0.75 + math.max(-1, math.min(1, yTarget - oldBauble.yOffset));
				oldBauble.yOffset = oldBauble.yOffset + oldBauble.ySpeed;
				oldBauble.rotVelocity = oldBauble.rotVelocity * 0.99;
				oldBauble.rotAngle = (oldBauble.rotAngle + oldBauble.rotVelocity) % (math.pi * 2);

				if oldBauble.yOffset < -11 then
					self.cashSound:Play(screenOffset + Vector(FrameMan.PlayerScreenWidth, FrameMan.PlayerScreenHeight) / 2);
					self.activity:SetTeamFunds(self.activity:GetTeamFunds(team) + gold, team);
					playerCombo.oldBauble = nil;
				elseif gold > 0 then
					local yOffset = oldBauble.yOffset;
					local digits = 1 + math.max(0, math.floor(math.log10(math.abs(gold))));
					local number = tostring(gold);
					local pos = screenOffset + Vector(57, 18);
					local textOffset = CFGetStringPixelWidth(currentFundsString, nil, false) - CFGetStringPixelWidth(number, nil, false);
					CFDrawString("+" .. number .. " oz", pos + Vector(textOffset, yOffset), nil, nil, false, nil, 0, 0, 0, screen);
					local pos = screenOffset + Vector(20, 18);
					local baubleIcon = self.goldCodes[gold > 300 and 3 or 2];
					CFDrawString(baubleIcon[1], pos + Vector(0, yOffset), 100, 12, baubleIcon[2], nil, 1, 1, oldBauble.rotAngle, screen);
				end
			end
		end
	end

	PrimitiveMan:DrawPrimitives(DrawBlendMode.NoBlend, 100, 100, 100, 100, primitivesThisFrame);
end
