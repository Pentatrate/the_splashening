local realSplashes = splashes
local splashes = {}

function splashes.imgui()
	if mod.config.splashTextWindow and the_splashening.splashes and cs.name == "Menu" and TheFunnyIsActivated and savedata.options.aprilFools.titleSplash and realSplashes then
		helpers.SetNextWindowPos(298,35,'ImGuiCond_FirstUseEver')
		helpers.SetNextWindowSize(616,650,'ImGuiCond_FirstUseEver')
		mod.config.splashTextWindow = imgui.Begin("Splash Texts##the_splashening", true)

		local configHelpers = utilitools.configHelpers
		configHelpers.setMod(mod)

		configHelpers.input("moreSplashes")
		imgui.Text("Disclaimer: Disabling will only remove splashes added by The Splashening\nSplashes added by ExtraStuff will remain")

		if imgui.Button("Generate Random") then
			cs.splash = realSplashes.gen()
		end

		if not the_splashening.splashes.cache or the_splashening.splashes.cache ~= #the_splashening.splashes.total then
			the_splashening.splashes.cache = #the_splashening.splashes.total
			the_splashening.splashes.categories = {}
			the_splashening.splashes.categoriesSorted = {}
			the_splashening.splashes.totalCache = {}
			the_splashening.splashes.totalCategories = {}

			the_splashening.splashes.specialCondition = {}
			the_splashening.splashes.specialCondition2 = {}

			-- special condition ones (not date based)
			for _, value in pairs(the_splashening.splashes.specialConditionLib) do
				if value.cond() then
					if value.init ~= nil then
						value.init(value)
					end
					table.insert(the_splashening.splashes.specialCondition, value)
					if the_splashening.splashes.specialCondition2[value] then
						modlog(mod, "[splashes] Duplicate special splash", value, the_splashening.splashes.specialCondition2[value], #the_splashening.splashes.specialCondition)
					end
					the_splashening.splashes.specialCondition2[value] = #the_splashening.splashes.specialCondition
				end
			end

			local function getVanilla(splash)
				local vanilla = { "added", "crankless", "crankful", "specialCondition" }
				for _, k in ipairs(vanilla) do
					local tbl = the_splashening.splashes[k]
					if tbl then
						for _, splash2 in ipairs(tbl) do
							if splash == splash2 then
								return true
							end
						end
					end
				end
				return false
			end
			local function getIndex(splash)
				if the_splashening.splashes.specialCondition2[splash] then
					return the_splashening.splashes.specialCondition2[splash] + 2 + #the_splashening.splashes.total
				end
				for i, splash2 in ipairs(the_splashening.splashes.total) do
					if splash == splash2 then
						return i + 2
					end
				end
				for i, splash2 in ipairs(the_splashening.splashes.additional) do
					if splash == splash2 then
						return i + 2 + #the_splashening.splashes.total + #the_splashening.splashes.specialCondition
					end
				end
			end
			local function insertSplash(splash, category, forceVanilla, forceIndex)
				if not the_splashening.splashes.categories[category] then
					table.insert(the_splashening.splashes.totalCategories, category)
				end
				the_splashening.splashes.categories[category] = the_splashening.splashes.categories[category] or {}
				the_splashening.splashes.categoriesSorted[category] = the_splashening.splashes.categoriesSorted[category] or {}

				if the_splashening.splashes.totalCache[splash] then
					-- if category ~= "added" then modlog(mod, "duplicate splash?", splash, category, the_splashening.splashes.totalCache[splash]) end
					return -- duplicate
				end
				local vanilla, index = forceVanilla or getVanilla(splash), forceIndex or getIndex(splash)
				the_splashening.splashes.totalCache[splash] = category
				the_splashening.splashes.categories[category][splash] = { vanilla = vanilla, index = index }
				table.insert(the_splashening.splashes.categoriesSorted[category], splash)
			end
			local function insertSplashes(table, category, forceVanilla, forceIndex)
				if not table then modlog(mod, "No splashes for", category, forceVanilla, forceIndex) return end
				for _, splash in ipairs(table) do
					insertSplash(splash, category, forceVanilla, forceIndex)
				end
			end

			insertSplashes(the_splashening.splashes.regular, "Regular Splashes")
			insertSplashes(the_splashening.splashes.crankless, "Crankless Splashes")
			insertSplashes(the_splashening.splashes.crankful, "Crankful Splashes")
			insertSplashes(the_splashening.splashes.datespecific, "Time Specific Splashes")
			insertSplashes(the_splashening.splashes.specialCondition, "Special Splashes")
			insertSplashes(the_splashening.splashes.added, "Otherwise Added Splashes")
			insertSplashes(the_splashening.splashes.additional, "More Splashes (The Splashening)")
			insertSplashes(the_splashening.splashes.total, "Other Modded Splashes (likely ExtraStuff)")

			insertSplash("There are actually " .. (

				-- the base splashes,
				#the_splashening.splashes.total
				-- +1 for this one being added right now
				-- +1 for the shiny splash in splashes.gen
				+ 2
				-- include the date specifics
				+ #the_splashening.splashes.datespecific
				+ #the_splashening.splashes.specialCondition
				-- add both cranky AND nocranky in (one has beed added to splashes already)
				+ (savedata.options.aprilFools.noCranky and #the_splashening.splashes.crankful or #the_splashening.splashes.crankless)

				-- The Splashening Splashes
				+ #the_splashening.splashes.additional

			) .. " total modded and vanilla splashes! Collect them all!", "More Splashes (The Splashening)", false, 2)
			insertSplash("[colour=2]You found the shiny splash text!", "Otherwise Added Splashes", true, 1)

			for category, array in pairs(the_splashening.splashes.categoriesSorted) do
				table.sort(array, function(a, b)
					local dataA = the_splashening.splashes.categories[category][a]
					local dataB = the_splashening.splashes.categories[category][b]
					if (not dataA.index) ~= (not dataB.index) then
						return not dataB.index
					end
					if not dataA.index then
						if type(a) ~= type(b) then return type(a) < type(b) end
						if type(a) ~= "string" then return tostring(a) < tostring(b) end
						return a < b
					end
					return dataA.index < dataB.index
				end)
			end
		end

		for _, category in ipairs(the_splashening.splashes.totalCategories) do
			imgui.SeparatorText(category .. "##the_splasheningSplashText")
			for _, splash in ipairs(the_splashening.splashes.categoriesSorted[category]) do
				local data = the_splashening.splashes.categories[category][splash]
				local index = data.index
				if not mod.config.moreSplashes and index then
					if index > 2 + #the_splashening.splashes.total + #the_splashening.splashes.specialCondition or index < 2 then
						index = nil
					else
						index = index - 1
					end
				end

				imgui.Text((index and "Nr. " .. index or "Not in splash pool") .. (data.vanilla and " (Vanilla)" or " (Modded)"))
				imgui.SameLine()
				local text = type(splash) == "table" and splash.text or tostring(splash)
				if imgui.Button(text .. "##" .. category .. tostring(splash)) then
					if realSplashes.gen then
						modlog(mod, index or splash)
						cs.splash = realSplashes.gen(index or splash)
					end
				end
			end
		end

		imgui.End()
	end
end

if the_splashening and the_splashening.splashes then
	the_splashening.splashes.cache = nil
end

return splashes