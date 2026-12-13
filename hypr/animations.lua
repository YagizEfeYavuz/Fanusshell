-- speed birimi 100 ms'dir (speed = 4 -> ~400 ms). Yay (spring) kullanan
-- animasyonlarda hareketin karakterini yayın sertlik/sönüm değerleri belirler.

local has_look, look = pcall(require, "look")
hl.config({ animations = { enabled = not has_look or look.animations ~= false } })

-- Material 3 bezier eğrileri
hl.curve("standard", { type = "bezier", points = { { 0.2, 0.0 }, { 0.0, 1.0 } } })
hl.curve("decel", { type = "bezier", points = { { 0.05, 0.7 }, { 0.1, 1.0 } } }) -- giriş
hl.curve("accel", { type = "bezier", points = { { 0.3, 0.0 }, { 0.8, 0.15 } } }) -- çıkış

-- Yaylar. Sönüm oranı = damping / (2 * sqrt(stiffness * mass)); 1'in altı hafif seker.
hl.curve("spatial", { type = "spring", mass = 1, stiffness = 250, damping = 25 }) -- ~0.79
hl.curve("gentle", { type = "spring", mass = 1, stiffness = 180, damping = 24 })  -- ~0.89

local function anim(leaf, speed, curve, style)
    local spec = { leaf = leaf, enabled = true, speed = speed, style = style }
    if curve == "spatial" or curve == "gentle" then
        spec.spring = curve
    else
        spec.bezier = curve
    end
    hl.animation(spec)
end

anim("global", 8, "standard")
anim("border", 5, "standard")
anim("windows", 4, "spatial")
anim("windowsIn", 4, "spatial", "popin 85%")
anim("windowsOut", 2, "accel", "popin 85%")
anim("windowsMove", 4.5, "spatial")
anim("fadeIn", 2.5, "decel")
anim("fadeOut", 2, "accel")
anim("layersIn", 4, "decel", "popin 92%")
anim("layersOut", 2, "accel", "fade")
anim("workspaces", 5, "gentle", "slidefade 30%")
anim("specialWorkspace", 4, "gentle", "slidevert")
