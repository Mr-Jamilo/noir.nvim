-- Development-only validation script.
--
-- Rebuilds the reference base46 theme, loads colors/noir.lua, and
-- compares every highlight group and terminal color. Exits non-zero on any
-- mismatch.
--
-- Usage:
--   nvim --headless -u NONE \
--     --cmd 'set rtp+=~/.local/share/nvim/lazy/base46' \
--     -c 'luafile scripts/validate.lua' -c 'qa!'

local script_path = debug.getinfo(1, "S").source:sub(2)
local repo_root = vim.fn.fnamemodify(script_path, ":h:h")

local base_theme = vim.env.NOIR_BASE_THEME or "flouromachine"
local accent = vim.env.NOIR_ACCENT or "#b18cff"
local harmony = tonumber(vim.env.NOIR_HARMONY or "0")
local background = vim.env.NOIR_BG or "#000000"

local base46 = require("base46")
base46.setup({})

local theme = vim.deepcopy(assert(base46.get_builtin_theme(base_theme)))
theme = base46.theme_harmonize(theme, accent, harmony)
theme = base46.theme_set_bg(theme, background)
base46.theme_tables["noir-reference"] = theme
base46.load("noir-reference")

local function capture()
  local raw = vim.api.nvim_get_hl(0, {})
  local out = {}
  for name, spec in pairs(raw) do
    local resolved = spec.link and vim.api.nvim_get_hl(0, { name = name, link = false }) or spec
    local normalized = {}
    for key, value in pairs(resolved) do
      if key ~= "link" then
        if key == "cterm" and type(value) == "table" then
          normalized[key] = vim.deepcopy(value)
        else
          normalized[key] = value
        end
      end
    end
    if next(normalized) then
      out[name] = normalized
    end
  end
  return out
end

local reference = capture()
local reference_term = {}
for i = 0, 15 do
  reference_term[i] = vim.g["terminal_color_" .. i]
end

vim.cmd("hi clear")
vim.opt.rtp:append(repo_root)
vim.cmd.colorscheme("noir")

local actual = capture()

local missing = {}
local different = {}
for name, expected in pairs(reference) do
  local got = actual[name]
  if not got then
    missing[#missing + 1] = name
  elseif not vim.deep_equal(expected, got) then
    different[#different + 1] = { name = name, expected = expected, actual = got }
  end
end

local extra = {}
for name in pairs(actual) do
  if not reference[name] then
    extra[#extra + 1] = name
  end
end

table.sort(missing)
table.sort(extra)
table.sort(different, function(a, b)
  return a.name < b.name
end)

print(string.format("reference groups: %d", vim.tbl_count(reference)))
print(string.format("actual groups:    %d", vim.tbl_count(actual)))
print(string.format("missing:          %d", #missing))
print(string.format("different:        %d", #different))
print(string.format("extra:            %d", #extra))
print(string.format("colors_name:      %s", tostring(vim.g.colors_name)))

local terminal_mismatch = {}
for i = 0, 15 do
  local got = vim.g["terminal_color_" .. i]
  if got ~= reference_term[i] then
    terminal_mismatch[#terminal_mismatch + 1] =
      string.format("%d: %s ~= %s", i, tostring(got), tostring(reference_term[i]))
  end
end
print(string.format("terminal diffs:   %d", #terminal_mismatch))

for i = 1, math.min(#missing, 20) do
  print("MISSING " .. missing[i])
end
for i = 1, math.min(#extra, 20) do
  print("EXTRA " .. extra[i])
end
for i = 1, math.min(#different, 20) do
  local d = different[i]
  print("DIFF " .. d.name)
  print("  expected " .. vim.inspect(d.expected):gsub("\n", " "))
  print("  actual   " .. vim.inspect(d.actual):gsub("\n", " "))
end
for _, line in ipairs(terminal_mismatch) do
  print("TERM " .. line)
end

if #missing == 0 and #different == 0 and #extra == 0 and #terminal_mismatch == 0 then
  print("RESULT: MATCH")
else
  print("RESULT: MISMATCH")
  vim.cmd("cq")
end
