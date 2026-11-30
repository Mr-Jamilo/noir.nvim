-- Static lualine theme matching colors/noir.lua.
-- No dependency on DMS, base46, or settings.json.

local colors = {
  black = "#000000",
  one_bg = "#191919",
  statusline_bg = "#2c293e",
  white = "#ffffff",
  red = "#fe4450",
  green = "#72f1b8",
  blue = "#61e2ff",
  yellow = "#ffcc00",
  purple = "#af6df9",
}

return {
  normal = {
    a = { bg = colors.blue, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.blue },
    c = { bg = colors.statusline_bg, fg = colors.white },
  },

  insert = {
    a = { bg = colors.green, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.green },
  },

  command = {
    a = { bg = colors.yellow, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.yellow },
  },

  visual = {
    a = { bg = colors.purple, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.purple },
  },

  replace = {
    a = { bg = colors.red, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.red },
  },

  terminal = {
    a = { bg = colors.green, fg = colors.black, gui = "bold" },
    b = { bg = colors.one_bg, fg = colors.green },
  },

  inactive = {
    a = { bg = colors.statusline_bg, fg = colors.blue, gui = "bold" },
    b = { bg = colors.statusline_bg, fg = colors.white },
    c = { bg = colors.statusline_bg, fg = colors.white },
  },
}
