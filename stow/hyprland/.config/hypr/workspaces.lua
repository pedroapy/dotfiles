-- ── Workspaces ─────────────────────────────────────
-- Assign workspaces to monitors. Persistent makes the workspace
-- always visible in waybar even when empty.
--
-- Setup: MSI G27CQ4 (primary, left) | AOC U27G4XM (right).
-- Matched by description, like monitors.lua, so a port change keeps them.

local LEFT  = "desc:Microstep MSI G27CQ4"
local RIGHT = "desc:AOC U27G4XM"

-- Primary monitor (left): workspaces 1..5
hl.workspace_rule({ workspace = "1", monitor = LEFT, default = true, persistent = true })
hl.workspace_rule({ workspace = "2", monitor = LEFT, persistent = true })
hl.workspace_rule({ workspace = "3", monitor = LEFT, persistent = true })
hl.workspace_rule({ workspace = "4", monitor = LEFT, persistent = true })
hl.workspace_rule({ workspace = "5", monitor = LEFT, persistent = true })

-- Secondary monitor (right): workspaces 6..10
hl.workspace_rule({ workspace = "6",  monitor = RIGHT, default = true, persistent = true })
hl.workspace_rule({ workspace = "7",  monitor = RIGHT, persistent = true })
hl.workspace_rule({ workspace = "8",  monitor = RIGHT, persistent = true })
hl.workspace_rule({ workspace = "9",  monitor = RIGHT, persistent = true })
hl.workspace_rule({ workspace = "10", monitor = RIGHT, persistent = true })
