-- Development-only generator for colors/noir.lua.
--
-- It reads the installed base46 plugin and snapshots one resolved theme into a
-- static colorscheme. The generated colorscheme does not depend on DMS,
-- base46, or settings.json at runtime.
--
-- Usage:
--   nvim --headless -u NONE \
--     --cmd 'set rtp+=~/.local/share/nvim/lazy/base46' \
--     -c 'luafile scripts/regenerate.lua' -c 'qa!'
--
-- Optional environment overrides:
--   NOIR_BASE_THEME  default: flouromachine
--   NOIR_ACCENT      default: #b18cff
--   NOIR_HARMONY     default: 0
--   NOIR_BG          default: #000000

local script_path = debug.getinfo(1, "S").source:sub(2)
local repo_root = vim.fn.fnamemodify(script_path, ":h:h")
local out_path = repo_root .. "/colors/noir.lua"

local base_theme = vim.env.NOIR_BASE_THEME or "flouromachine"
local accent = vim.env.NOIR_ACCENT or "#b18cff"
local harmony = tonumber(vim.env.NOIR_HARMONY or "0")
local background = vim.env.NOIR_BG or "#000000"

vim.o.background = "dark"

local base46 = require("base46")
base46.setup({})

local function normalize(spec)
  local out = {}
  for key, value in pairs(spec) do
    if key ~= "link" then
      if key == "cterm" and type(value) == "table" then
        out[key] = vim.deepcopy(value)
      else
        out[key] = value
      end
    end
  end
  return out
end

vim.cmd("hi clear")
local baseline = {}
for name, spec in pairs(vim.api.nvim_get_hl(0, {})) do
  local resolved = spec.link and vim.api.nvim_get_hl(0, { name = name, link = false }) or spec
  local normalized = normalize(resolved)
  if next(normalized) then
    baseline[name] = normalized
  end
end

local theme = vim.deepcopy(assert(base46.get_builtin_theme(base_theme)))
theme = base46.theme_harmonize(theme, accent, harmony)
theme = base46.theme_set_bg(theme, background)

base46.theme_tables["noir"] = theme
base46.load("noir")

local function to_hex(value)
  if type(value) == "number" then
    if value < 0 then
      return nil
    end
    return string.format("#%06x", value)
  end
  return value
end

local color_keys = { "fg", "bg", "sp" }
local bool_keys = {
  "bold",
  "italic",
  "underline",
  "undercurl",
  "underdouble",
  "underdotted",
  "underdashed",
  "strikethrough",
  "reverse",
  "nocombine",
  "standout",
}
local cterm_keys = { "ctermfg", "ctermbg" }
local cterm_attr_keys = bool_keys

local raw = vim.api.nvim_get_hl(0, {})
local names = vim.tbl_keys(raw)
table.sort(names)

local groups = {}
for _, name in ipairs(names) do
  local spec = raw[name]
  if spec.link then
    spec = vim.api.nvim_get_hl(0, { name = name, link = false })
  end

  local normalized = normalize(spec)
  if baseline[name] ~= nil and next(normalized) == nil then
    groups[#groups + 1] = string.format("    [%q] = {},", name)
  elseif next(normalized) and not vim.deep_equal(normalized, baseline[name]) then
    local fields = {}
    for _, key in ipairs(color_keys) do
      local color = to_hex(spec[key])
      if color ~= nil then
        fields[#fields + 1] = string.format("%s = %q", key, color)
      end
    end
    for _, key in ipairs(bool_keys) do
      if spec[key] then
        fields[#fields + 1] = string.format("%s = true", key)
      end
    end
    for _, key in ipairs(cterm_keys) do
      local value = spec[key]
      if value ~= nil then
        if type(value) == "string" then
          fields[#fields + 1] = string.format("%s = %q", key, value)
        else
          fields[#fields + 1] = string.format("%s = %s", key, tostring(value))
        end
      end
    end
    if type(spec.cterm) == "table" then
      local cterm_fields = {}
      for _, key in ipairs(cterm_attr_keys) do
        if spec.cterm[key] then
          cterm_fields[#cterm_fields + 1] = string.format("%s = true", key)
        end
      end
      if #cterm_fields > 0 then
        fields[#fields + 1] = string.format("cterm = { %s }", table.concat(cterm_fields, ", "))
      end
    elseif spec.cterm == true then
      fields[#fields + 1] = "cterm = true"
    end
    if spec.blend ~= nil then
      fields[#fields + 1] = string.format("blend = %d", spec.blend)
    end

    if #fields > 0 then
      groups[#groups + 1] = string.format("    [%q] = { %s },", name, table.concat(fields, ", "))
    end
  end
end

local base16 = theme.base_16
local term = {
  "base01",
  "base08",
  "base0B",
  "base0A",
  "base0D",
  "base0E",
  "base0C",
  "base05",
  "base03",
  "base08",
  "base0B",
  "base0A",
  "base0D",
  "base0E",
  "base0C",
  "base07",
}

local terminal_lines = {}
for _, key in ipairs(term) do
  terminal_lines[#terminal_lines + 1] = string.format("  %q,", base16[key])
end

local palette_order = {
  "black",
  "darker_black",
  "black2",
  "one_bg",
  "one_bg2",
  "one_bg3",
  "grey",
  "grey_fg",
  "grey_fg2",
  "light_grey",
  "line",
  "white",
  "red",
  "baby_pink",
  "pink",
  "green",
  "vibrant_green",
  "blue",
  "nord_blue",
  "yellow",
  "sun",
  "purple",
  "dark_purple",
  "teal",
  "orange",
  "cyan",
  "statusline_bg",
  "lightbg",
  "pmenu_bg",
  "folder_bg",
}
local palette_lines = {}
for _, key in ipairs(palette_order) do
  palette_lines[#palette_lines + 1] = string.format("  %s = %q,", key, theme.base_30[key])
end

local lines = {
  "-- noir.lua",
  "--",
  "-- Static snapshot of the DMS/base46 Neovim theme: " .. base_theme .. " (harmony " .. tostring(harmony) .. ")",
  "-- with an AMOLED black background. Generated from the active DMS setup.",
  "--",
  "-- This file has no runtime dependency on DMS, base46, or settings.json.",
  "",
  'vim.o.background = "dark"',
  "",
  'vim.cmd("hi clear")',
  "",
  'vim.g.colors_name = "noir"',
  "",
  "local palette = {",
}
vim.list_extend(lines, palette_lines)
vim.list_extend(lines, {
  "}",
  "",
  "-- Terminal colors (base46 mapping).",
  "local terminal = {",
})
vim.list_extend(lines, terminal_lines)
vim.list_extend(lines, {
  "}",
  "for index, color in ipairs(terminal) do",
  '  vim.g["terminal_color_" .. (index - 1)] = color',
  "end",
  "",
  "-- Highlight groups captured from the active base46 theme.",
  "local groups = {",
})
vim.list_extend(lines, groups)
vim.list_extend(lines, {
  "}",
  "",
  "for name, spec in pairs(groups) do",
  "  vim.api.nvim_set_hl(0, name, spec)",
  "end",
  "",
  "return palette",
  "",
})

vim.fn.writefile(lines, out_path)
print(string.format("wrote %s (%d groups)", out_path, #groups))
