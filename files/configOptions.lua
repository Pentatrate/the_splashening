return {
	tooltips = {
		type = "combo",
		name = "Tooltips",
		tooltips = { short = "Tooltip length when hovering" },
		values = { "long", "short", "none" },
		valueTooltips = {
			{ long = "When hovering over menu options, display a detailed tooltip", short = "Display detailed tooltip" },
			{ short = "Shorten tooltip" }
		},
		default = "long"
	},
	search = {
		type = "text",
		name = "Search",
		tooltips = { short = "Search for configs" },
		default = "",
		off = ""
	},
	splashTextWindow = {
		type = "bool",
		name = "Splash Text Window",
		tooltips = { short = "Shows a window to set the current splash text" },
		default = true,
		off = false
	},
	moreSplashes = {
		type = "bool",
		name = "More Splashes",
		tooltips = { short = "\"moar splash text with more refrences and community funnies™\"\n- Gotchfutchian" },
		default = true,
		off = false
	}
}
