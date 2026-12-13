. "$(dirname -- "$0")/lib.sh"
command -v lua >/dev/null || exit 77
out="$(KEYBINDS="$REPO/hypr/keybinds.lua" lua -e '
local any
any = setmetatable({}, { __index = function() return any end, __call = function() return any end })
hl = setmetatable({}, { __index = function() return any end })
hl.dsp = setmetatable({ exec_cmd = function(c) return c end }, { __index = function() return any end })
hl.bind = function(k, d) if type(d) == "string" then print(k .. " => " .. d) end end
dofile(os.getenv("KEYBINDS"))' </dev/null)"
bind() { grep -E "^$1 => .*$2" <<<"$out" >/dev/null || fail "$1 -> $2 yok"; }
bind "SUPER \+ SHIFT \+ S" "fanusshell shot region"
bind "Print" "fanusshell shot screen"
bind "SUPER \+ SHIFT \+ R" "fanusshell record region"
bind "SUPER \+ ALT \+ R" "fanusshell record screen"
bind "SUPER \+ SHIFT \+ L" "fanusshell suspend"
finish
