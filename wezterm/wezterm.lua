local wezterm = require("wezterm")
local act = wezterm.action
local config = {}

-- Mux server: GUI auto-attaches; closing the window keeps sessions alive.
config.unix_domains = { { name = "unix" } }
config.default_gui_startup_args = { "connect", "unix" }

-- Shell and CWD
config.default_prog = { "zsh", "-l" }
config.default_cwd = os.getenv("HOME")

config.launch_menu = {
	{ label = "Zsh",  args = { "zsh", "-l" } },
	{ label = "Bash", args = { "bash", "-l" } },
}

-- Appearance
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 12.0
config.color_scheme = "Dracula"
config.window_decorations = "RESIZE"
config.use_fancy_tab_bar = false
config.tab_bar_at_bottom = false
config.hide_tab_bar_if_only_one_tab = false
config.window_padding = { left = 5, right = 5, top = 5, bottom = 5 }

-- Startup: spawn one window in the "default" workspace
wezterm.on("gui-startup", function()
	wezterm.mux.spawn_window({
		workspace = "default",
		args = { "zsh", "-l" },
		cwd = os.getenv("HOME"),
	})
	wezterm.mux.set_active_workspace("default")
end)

-- Tab titles: "  [N]  "
wezterm.on("format-tab-title", function(tab, tabs)
	for i, t in ipairs(tabs) do
		if t.tab_id == tab.tab_id then
			return string.format("  [%d]  ", i)
		end
	end
end)

-- MRU tracking: most-recently-used workspaces (newest first, excludes current).
local workspace_mru = {}

local function mru_promote(name)
	for i, n in ipairs(workspace_mru) do
		if n == name then
			table.remove(workspace_mru, i)
			break
		end
	end
	table.insert(workspace_mru, 1, name)
end

-- Build the picker list for leader+s: current workspace at the top,
-- then MRU history (most recent first), then any new workspaces not yet seen.
local function workspace_picker_order(current)
	local live = {}
	for _, n in ipairs(wezterm.mux.get_workspace_names()) do
		live[n] = true
	end

	local result, seen = {}, {}
	if live[current] then
		table.insert(result, current)
		seen[current] = true
	end
	for _, n in ipairs(workspace_mru) do
		if live[n] and not seen[n] then
			table.insert(result, n)
			seen[n] = true
		end
	end
	for n in pairs(live) do
		if not seen[n] then
			table.insert(result, n)
			seen[n] = true
		end
	end
	return result
end

-- Left status: current workspace name on a purple badge.
local last_seen_workspace_by_window = {}
wezterm.on("update-status", function(window)
	local wid = window:window_id()
	local ws = window:active_workspace()
	local prev = last_seen_workspace_by_window[wid]
	if prev and prev ~= ws then
		mru_promote(prev)
	end
	last_seen_workspace_by_window[wid] = ws

	window:set_left_status(wezterm.format({
		{ Background = { Color = "#bd93f9" } },
		{ Foreground = { Color = "#282a36" } },
		{ Text = "  " .. ws .. "  " },
	}))
end)

-- Leader: Alt+a (press and release, then next key within 1500ms)
-- NOTE: Hyprland binds many alt+<key> combinations; alt+a is intentionally
-- left unbound there so WezTerm receives it as the leader.
config.leader = { key = "a", mods = "ALT", timeout_milliseconds = 1500 }

-- Helper: delete a workspace by name. If it is the active workspace,
-- auto-switch to the next alphabetical workspace first. If it is the only
-- one, spawn a fresh "default" (or "scratch") so we are never workspace-less.
local function delete_workspace(win, pane, victim)
	local names = wezterm.mux.get_workspace_names()
	table.sort(names)

	if victim == win:active_workspace() then
		local target
		for _, n in ipairs(names) do
			if n ~= victim then target = n; break end
		end
		if not target then
			target = (victim == "default") and "scratch" or "default"
			wezterm.mux.spawn_window({
				workspace = target,
				args = { "zsh", "-l" },
				cwd = os.getenv("HOME"),
			})
		end
		win:perform_action(act.SwitchToWorkspace({ name = target }), pane)
	end

	for _, mux_win in ipairs(wezterm.mux.all_windows()) do
		if mux_win:get_workspace() == victim then
			local gui = mux_win:gui_window()
			for _, tab in ipairs(mux_win:tabs()) do
				pcall(function()
					tab:activate()
					if gui then
						gui:perform_action(
							act.CloseCurrentTab({ confirm = false }),
							tab:active_pane()
						)
					end
				end)
			end
		end
	end
end

-- Recursive prune picker: open the workspace list (excluding the active one),
-- delete the chosen workspace, then reopen the picker until the user presses
-- Esc or no workspaces remain to prune.
local function open_prune_picker(win, pane, skip)
	skip = skip or {}
	local current = win:active_workspace()
	local choices = {}
	for _, name in ipairs(wezterm.mux.get_workspace_names()) do
		if name ~= current and not skip[name] then
			table.insert(choices, { id = name, label = name })
		end
	end

	if #choices == 0 then
		win:toast_notification("WezTerm prune", "No other workspaces to prune", nil, 3000)
		return
	end

	win:perform_action(
		act.InputSelector({
			title = "Prune workspace (Esc to exit)",
			fuzzy = true,
			choices = choices,
			action = wezterm.action_callback(function(inner_win, inner_pane, id, _label)
				if not id then return end
				delete_workspace(inner_win, inner_pane, id)
				wezterm.time.call_after(0.3, function()
					local still_alive = false
					for _, n in ipairs(wezterm.mux.get_workspace_names()) do
						if n == id then still_alive = true; break end
					end
					if still_alive then
						inner_win:toast_notification(
							"WezTerm prune",
							"Failed to delete '" .. id .. "'. Skipping.",
							nil,
							3000
						)
						skip[id] = true
					end
					open_prune_picker(inner_win, inner_win:active_pane(), skip)
				end)
			end),
		}),
		pane
	)
end

config.keys = {
	-- Tabs by number
	{ key = "1", mods = "CTRL", action = act.ActivateTab(0) },
	{ key = "2", mods = "CTRL", action = act.ActivateTab(1) },
	{ key = "3", mods = "CTRL", action = act.ActivateTab(2) },
	{ key = "4", mods = "CTRL", action = act.ActivateTab(3) },
	{ key = "5", mods = "CTRL", action = act.ActivateTab(4) },
	{ key = "6", mods = "CTRL", action = act.ActivateTab(5) },
	{ key = "7", mods = "CTRL", action = act.ActivateTab(6) },
	{ key = "8", mods = "CTRL", action = act.ActivateTab(7) },
	{ key = "9", mods = "CTRL", action = act.ActivateTab(8) },

	-- Panes: split / navigate / resize / close / fullscreen
	{ key = "v",          mods = "CTRL|ALT", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },
	{ key = "h",          mods = "CTRL|ALT", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
	{ key = "LeftArrow",  mods = "ALT",      action = act.ActivatePaneDirection("Left") },
	{ key = "RightArrow", mods = "ALT",      action = act.ActivatePaneDirection("Right") },
	{ key = "UpArrow",    mods = "ALT",      action = act.ActivatePaneDirection("Up") },
	{ key = "DownArrow",  mods = "ALT",      action = act.ActivatePaneDirection("Down") },
	{ key = "LeftArrow",  mods = "CTRL|ALT", action = act.AdjustPaneSize({ "Left", 5 }) },
	{ key = "RightArrow", mods = "CTRL|ALT", action = act.AdjustPaneSize({ "Right", 5 }) },
	{ key = "UpArrow",    mods = "CTRL|ALT", action = act.AdjustPaneSize({ "Up", 2 }) },
	{ key = "DownArrow",  mods = "CTRL|ALT", action = act.AdjustPaneSize({ "Down", 2 }) },
	{ key = "q",          mods = "CTRL|ALT", action = act.CloseCurrentPane({ confirm = true }) },
	{ key = "f",          mods = "CTRL|ALT", action = act.ToggleFullScreen },

	-- Workspaces (leader = Alt+a)
	{
		key = "s",
		mods = "LEADER",
		action = wezterm.action_callback(function(win, pane)
			local choices = {}
			for _, name in ipairs(workspace_picker_order(win:active_workspace())) do
				table.insert(choices, { id = name, label = name })
			end
			win:perform_action(
				act.InputSelector({
					title = "Switch workspace",
					fuzzy = true,
					choices = choices,
					action = wezterm.action_callback(function(inner_win, inner_pane, id, _label)
						if id then
							inner_win:perform_action(act.SwitchToWorkspace({ name = id }), inner_pane)
						end
					end),
				}),
				pane
			)
		end),
	},
	{ key = "c", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
	{ key = "a", mods = "LEADER", action = act.SendKey({ key = "a", mods = "CTRL" }) },

	{
		key = "n",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "New workspace name:",
			action = wezterm.action_callback(function(win, pane, line)
				if line and line ~= "" then
					win:perform_action(act.SwitchToWorkspace({ name = line }), pane)
				end
			end),
		}),
	},

	{
		key = "r",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "Rename workspace to:",
			action = wezterm.action_callback(function(win, _, line)
				if line and line ~= "" then
					wezterm.mux.rename_workspace(win:active_workspace(), line)
				end
			end),
		}),
	},

	{
		key = "l",
		mods = "LEADER",
		action = wezterm.action_callback(function(win)
			win:toast_notification(
				"WezTerm workspaces",
				table.concat(wezterm.mux.get_workspace_names(), "\n"),
				nil,
				4000
			)
		end),
	},

	{
		key = "D",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "Delete current workspace? Type 'y' to confirm:",
			action = wezterm.action_callback(function(win, pane, line)
				if line ~= "y" and line ~= "yes" then return end
				delete_workspace(win, pane, win:active_workspace())
			end),
		}),
	},

	{
		key = "X",
		mods = "LEADER",
		action = wezterm.action_callback(function(win, pane)
			open_prune_picker(win, pane)
		end),
	},

	-- Close GUI window (mux keeps running; to fully kill it run:
	--   pkill -f wezterm-mux-server)
	{
		key = "Q",
		mods = "LEADER",
		action = act.PromptInputLine({
			description = "Close GUI window? (mux keeps running). Type 'y':",
			action = wezterm.action_callback(function(win, pane, line)
				if line == "y" or line == "yes" then
					win:perform_action(act.QuitApplication, pane)
				end
			end),
		}),
	},

	-- Cycle workspaces under leader
	{ key = "Tab", mods = "LEADER",       action = act.SwitchWorkspaceRelative(1) },
	{ key = "Tab", mods = "LEADER|SHIFT", action = act.SwitchWorkspaceRelative(-1) },

	-- Browser-style cycling (no leader)
	{ key = "Tab", mods = "CTRL",           action = act.ActivateTabRelative(1) },
	{ key = "Tab", mods = "CTRL|SHIFT",     action = act.ActivateTabRelative(-1) },
	{ key = "Tab", mods = "CTRL|ALT",       action = act.SwitchWorkspaceRelative(1) },
	{ key = "Tab", mods = "CTRL|ALT|SHIFT", action = act.SwitchWorkspaceRelative(-1) },
}

return config
