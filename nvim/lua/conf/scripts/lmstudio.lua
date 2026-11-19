-- leave as nil or empty to use lm studio default model or model name (pass to lms chat)
local model = nil

----------------------------------------
----- BASE FUNCTIONALITY----------------
----------------------------------------
-- form command arguments for lm studio's cli; if a prompt is supplied, pass with -p option
local function lms_cmd(prompt)
    local cmd = { "lms", "chat" }

    if model and model ~= "" then
        table.insert(cmd, model)
    end
    if prompt and prompt ~= "" then
        vim.list_extend(cmd, { "-p", prompt })
    end

    return cmd
end

-- run LM Studio and collect its output
-- 'on_chunk' is called as outuput arrives; 'on_done' receives the full response at end of process or nil if the command fails
local function run_lms(prompt, on_chunk, on_done)
    local chunks = {}

    vim.system(lms_cmd(prompt), {
        text = true,
        stdout = function(_, data)
            if data and data ~= "" then
                table.insert(chunks, data)
                if on_chunk then
                    vim.schedule(function() on_chunk(data) end)
                end
            end
        end,
    }, function(result)
            -- schedule neovim API calls on the main loop
        vim.schedule(function()
            if result.code ~= 0 then
                vim.notify(vim.trim(result.stderr or "") ~= "" and vim.trim(result.stderr)
                    or "LM Studio command failed", vim.log.levels.ERROR)
                if on_done then on_done(nil) end
                return
            end

            local response = vim.trim(table.concat(chunks))
            if response == "" then
                vim.notify("LM Studio returned an empty response.", vim.log.levels.WARN)
                if on_done then on_done(nil) end
                return
            end

            if on_done then on_done(response) end
        end)
    end)
end

-- open an interactive LM Studio chat in a new left-side terminal split
local function open_side_chat()
    vim.cmd("topleft vsplit")
    vim.cmd("enew")

    -- keep the terminal butter hidden instead of deleting it when abandoned
    vim.bo.bufhidden = "hide"
    
    vim.fn.termopen(lms_cmd())
    vim.cmd("startinsert")
end

----------------------------------------
----- SELECT AND COMMENT----------------
----------------------------------------
-- return the text selected in visual mode
local function get_selection()
    local start_pos = vim.api.nvim_buf_get_mark(0, "<")
    local end_pos = vim.api.nvim_buf_get_mark(0, ">")

    -- convert the mark rows to zero-based indices for the neovim API
    local start_row, start_col = start_pos[1] - 1, start_pos[2]
    local end_row, end_col = end_pos[1] - 1, end_pos[2]

    -- Normalize the marks in case the selectionw as made backwards
    if start_row > end_row or (start_row == end_row and start_col > end_col) then
        start_row, end_row = end_row, start_row
        start_col, end_col = end_col, start_col
    end

    -- characterwise selections use an incluside ending column
    if vim.fn.visualmode() == "v" or vim.fn.visualmode() == "s" then
        end_col = end_col + 1
    end

    return table.concat(
        vim.api.nvim_buf_get_text(0, start_row, start_col, end_row, end_col, {}),
        "\n"
    )
end

-- format each line of text using the current filetype's comment string
local function as_comments(text, commentstring)
    local parts = vim.split(commentstring or "", "%s", { plain = true })
    if #parts < 2 then return nil end

    local prefix, suffix = vim.trim(parts[1]), vim.trim(parts[2])
    local lines = {}

    for _, line in ipairs(vim.split(text, "\n", { plain = true })) do
        local comment = prefix .. (line ~= "" and " " .. line or "")
        if suffix ~= "" then comment = comment .. " " .. suffix end
        table.insert(lines, comment)
    end

    return lines
end

-- add generated text as comments at the end of the given buffer
local function append_comments(buf, text)
    local lines = as_comments(text, vim.bo[buf].commentstring)
    if not lines then
        vim.notify("No usable 'commentstring' is set for this filetype.", vim.log.levels.ERROR)
        return
    end

    -- add a blank line before the generated comments
    local row = vim.api.nvim_buf_line_count(buf)
    vim.api.nvim_buf_set_lines(buf, row, row, false, { "" })
    vim.api.nvim_buf_set_lines(buf, row + 1, row + 1, false, lines)
end

-- ask LM Studio a question about the current visual-mode selection (response shown in a popup, then later appended to the original buffer as comments)
local function ask_about_selection()
    local buf, selection = vim.api.nvim_get_current_buf(), get_selection()

    vim.ui.input({ prompt = "Prompt: " }, function(prompt)
        if not prompt or vim.trim(prompt) == "" then return end

        local popup = vim.api.nvim_create_buf(false, true)
        local width = math.max(40, math.floor(vim.o.columns * 0.7))
        local height = math.max(8, math.floor(vim.o.lines * 0.6))
        local win = vim.api.nvim_open_win(popup, true, {
            relative = "editor",
            width = width,
            height = height,
            row = math.floor((vim.o.lines - height) / 2),
            col = math.floor((vim.o.columns - width) / 2),
            style = "minimal",
            border = "rounded",
            title = " LM Studio ",
            title_pos = "center",
        })

        vim.api.nvim_buf_set_lines(popup, 0, -1, false, { "Generating…" })
        vim.bo[popup].modifiable = false

        local response_chunks = {}
        run_lms(prompt .. "\n\nSelected text:\n" .. selection, function(chunk)
            table.insert(response_chunks, chunk)
            if vim.api.nvim_buf_is_valid(popup) then
                vim.bo[popup].modifiable = true
                vim.api.nvim_buf_set_lines(
                    popup, 0, -1, false,
                    vim.split(table.concat(response_chunks), "\n", { plain = true })
                )
                vim.bo[popup].modifiable = false
            end
        end, function(response)
            if response and vim.api.nvim_buf_is_valid(buf) then
                append_comments(buf, response)
            end
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
        end)
    end)
end

----------------------------------------
----- KEYMAPS---------------------------
----------------------------------------
vim.keymap.set("n", "<leader>l", open_side_chat, {
    silent = true,
    desc = "LM Studio: open chat in left pane",
})

vim.keymap.set("x", "<leader>l", ask_about_selection, {
    silent = true,
    desc = "LM Studio: prompt about selection and append response",
})
