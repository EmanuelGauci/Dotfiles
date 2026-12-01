vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local function open_lazygit_popup()
    local original_win = vim.api.nvim_get_current_win()
    local buf = vim.api.nvim_create_buf(false, true)

    local width = math.floor(vim.o.columns * 0.85)
    local height = math.floor(vim.o.lines * 0.80)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
    })


    vim.fn.termopen({ "lazydocker"}, {
        on_exit = function()
            vim.schedule(function()
                if vim.api.nvim_win_is_valid(win) then
                    vim.api.nvim_win_close(win, true)
                end
                if vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_delete(buf, { force = true })
                end
                if vim.api.nvim_win_is_valid(original_win) then
                    vim.api.nvim_set_current_win(original_win)
                end
            end)
        end,
    })

    local chan = vim.b[buf].terminal_job_id
    vim.keymap.set("t", "<Esc>", function()
        vim.api.nvim_chan_send(chan, "\27")
    end, { buffer = buf, desc = "Send Escape to lazygit" })


    vim.cmd("startinsert")
end

vim.keymap.set("n", "<leader>d", open_lazygit_popup, { desc = "lazy docker popup" })
