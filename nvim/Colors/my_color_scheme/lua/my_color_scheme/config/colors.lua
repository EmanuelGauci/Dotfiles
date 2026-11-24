local M = {}

function M.setup()
    local palette = {
        bg_1 = "#000000",
        bg_2 = "#17191D",
        fg_1 = "#E0E3E8",
        fg_2 = "#A38BBF",

        red = "#9A6470",
        green = "#718D8D",
        blue = "#587B98",
        yellow = "#9A8C9E",
        purple = "#806D98",
        cyan = "#7EAAA9",
        gray = "#565D6B",
    }

    -- define highlight groups
    local highlights = {
        Normal = { fg = palette.fg_1, bg = palette.bg_1 },
        Comment = { fg = palette.gray, italic = true },
        Keyword = { fg = palette.purple, bold = true },
        String = { fg = palette.green },
        Number = { fg = palette.yellow },
        LineNr = { fg = palette.gray },
        CursorLine = { bg = palette.bg_2 },
        StatusLine = { fg = palette.fg_2, bg = palette.bg_2 },
        Visual = { bg = palette.blue, fg = palette.fg_1 },
    }

    for group, opts in pairs(highlights) do
        vim.api.nvim_set_hl(0, group, opts)
    end
end

return M

