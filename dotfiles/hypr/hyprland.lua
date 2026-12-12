require("modules.settings")

local monitors = require("modules.monitors")
-- Display mode: "extend", "laptop-only", or "external-only".
monitors.set_display_mode("external-only")

require("modules.animations")
require("modules.binds")
require("modules.plugins")
require("modules.autostart")
