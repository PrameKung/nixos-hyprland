local laptop_outputs = { "eDP-1", "eDP-2" }
local laptop_output_set = {
  ["eDP-1"] = true,
  ["eDP-2"] = true,
}

local function configure_laptop(disabled)
  for _, output in ipairs(laptop_outputs) do
    if disabled then
      hl.monitor({
        output = output,
        disabled = true,
      })
    else
      hl.monitor({
        output = output,
        mode = "2560x1600@60.00",
        position = "1920x0",
        -- 1.25 divides the native resolution exactly and avoids bottom-row damage.
        scale = 1.25,
      })
    end
  end
end

configure_laptop(false)

hl.monitor({
  output = "DP-10",
  mode = "1920x1080@165.00",
  position = "0x0",
  scale = 1,
})

local function external_monitor_connected()
  for _, monitor in ipairs(hl.get_monitors()) do
    if not laptop_output_set[monitor.name] and monitor.name ~= "FALLBACK" then
      return true
    end
  end

  return false
end

local external_was_connected = nil

local function update_laptop_monitor()
  local external_is_connected = external_monitor_connected()

  if external_is_connected == external_was_connected then
    return
  end

  external_was_connected = external_is_connected
  configure_laptop(external_is_connected)
end

local pending_update = nil

local function schedule_laptop_monitor_update()
  if pending_update ~= nil then
    pending_update:set_enabled(false)
  end

  pending_update = hl.timer(function()
    pending_update = nil
    update_laptop_monitor()
  end, {
    timeout = 500,
    type = "oneshot",
  })
end

hl.on("monitor.layout_changed", schedule_laptop_monitor_update)
hl.on("config.reloaded", schedule_laptop_monitor_update)

schedule_laptop_monitor_update()
