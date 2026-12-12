local laptop_outputs = { "eDP-1", "eDP-2" }

local function configure_laptop(output)
  hl.monitor({
    output = output,
    mode = "2560x1600@60.00",
    position = "1920x0",
    -- 1.25 divides the native resolution exactly and avoids bottom-row damage.
    scale = 1.25,
  })
end

local function configure_external(output)
  if output == "DP-10" then
    hl.monitor({
      output = output,
      mode = "1920x1080@165.00",
      position = "0x0",
      scale = 1,
    })
  else
    hl.monitor({ output = output, mode = "preferred", position = "auto", scale = 1 })
  end
end

-- Extend is the default layout.
for _, output in ipairs(laptop_outputs) do
  configure_laptop(output)
end
configure_external("DP-10")

local function connected_outputs()
  local laptop, external = {}, {}

  for _, monitor in ipairs(hl.get_monitors({ all = true })) do
    local output = monitor.name
    if output == "eDP-1" or output == "eDP-2" then
      table.insert(laptop, output)
    elseif output ~= "FALLBACK" then
      table.insert(external, output)
    end
  end

  return laptop, external
end

local function external_monitor_connected()
  local _, external = connected_outputs()
  return #external > 0
end

local function set_display_mode(mode)
  assert(mode == "extend" or mode == "laptop-only" or mode == "external-only", "Unknown display mode")

  local laptop, external = connected_outputs()
  if mode == "laptop-only" and #laptop == 0 then
    return false, "No laptop panel detected"
  end
  if mode == "external-only" and #external == 0 then
    return false, "No external monitor detected"
  end

  -- Enable the destination before disabling the other outputs.
  if mode ~= "external-only" then
    for _, output in ipairs(laptop) do
      configure_laptop(output)
    end
  end
  if mode ~= "laptop-only" then
    for _, output in ipairs(external) do
      configure_external(output)
    end
  end

  local disabled = mode == "laptop-only" and external or mode == "external-only" and laptop
  if disabled then
    for _, output in ipairs(disabled) do
      hl.monitor({ output = output, disabled = true })
    end
  end

  return true
end

return {
  external_monitor_connected = external_monitor_connected,
  set_display_mode = set_display_mode,
}
