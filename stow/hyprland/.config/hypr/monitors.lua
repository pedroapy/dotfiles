-- Layout, left to right: MSI G27CQ4 (1440p) | AOC U27G4XM (4K).
--
-- Outputs are matched by description instead of by port, so moving a cable to
-- another GPU output keeps the layout. `hyprctl monitors all` prints each
-- description and the modes its link currently offers.

-- MSI G27CQ4 on DisplayPort: 1440p at its native 165Hz. Over HDMI it was held
-- at 60Hz, because that link only ran at HDMI 1.4 speeds.
hl.monitor({ output = "desc:Microstep MSI G27CQ4", mode = "2560x1440@164.80", position = "0x0",    scale = 1.0 })

-- AOC U27G4XM: 4K at 160Hz. scale 1.5 divides evenly (3840/1.5 = 2560,
-- 2160/1.5 = 1440), so its logical size matches the MSI and the two tile
-- without gaps or overlap. If the link drops or flickers at 160Hz, the panel
-- also offers 144, 120 and 100Hz at 4K.
hl.monitor({ output = "desc:AOC U27G4XM",          mode = "3840x2160@160.00", position = "2560x0", scale = 1.5 })
