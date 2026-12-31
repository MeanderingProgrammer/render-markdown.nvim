local display = require('render-markdown.lib.display')
local str = require('render-markdown.lib.str')

---@class render.md.rows.Segment
---@field col integer display column
---@field line? render.md.mark.Line same on every row
---@field lines? render.md.mark.Line[] one for each row

---Draws the rows other plugins hang below their inline text (inline_rows)
---as virtual lines under the buffer row. Table rows draw their own.
---@class render.md.render.Rows
local M = {}

---@param context render.md.request.Context
---@param marks render.md.Marks
function M.run(context, marks)
    for row, items in pairs(context.rows) do
        ---@param mark render.md.Mark
        local own = vim.tbl_filter(function(mark)
            return mark.start_row == row
        end, marks:get())
        local lines = M.lines(context, row, items, own)
        marks:add(context.config, true, row, 0, { virt_lines = lines })
    end
end

---@private
---@param context render.md.request.Context
---@param row integer
---@param items render.md.foreign.Rows[]
---@param own render.md.Mark[] marks of this handler on the row
---@return render.md.mark.Line[]
function M.lines(context, row, items, own)
    local text = vim.api.nvim_buf_get_lines(context.buf, row, row + 1, false)[1]
    ---@type render.md.node.Body
    local body = {
        start_row = row,
        end_row = row,
        start_col = 0,
        end_col = #text,
        text = text,
    }
    ---@param col integer
    ---@return integer
    local function column(col)
        local result = display.width(context, body, col)
        for _, mark in ipairs(own) do
            local opts = mark.opts
            if opts.virt_text_pos == 'inline' and mark.start_col <= col then
                result = result + str.line_width(opts.virt_text)
            end
            if opts.conceal and opts.end_col and opts.end_col <= col then
                local hidden = text:sub(mark.start_col + 1, opts.end_col)
                result = result - str.width(hidden)
            end
        end
        return result
    end

    local background = nil ---@type render.md.mark.Hl?
    local full = vim.o.columns
    local segments = {} ---@type render.md.rows.Segment[]
    local height = 0
    for _, mark in ipairs(own) do
        local opts = mark.opts
        if mark.conceal == 'quote' then
            local col = column(mark.start_col)
            segments[#segments + 1] = { col = col, line = opts.virt_text }
        elseif opts.hl_eol then
            background = opts.hl_group
        elseif opts.virt_text_win_col then
            full = opts.virt_text_win_col
        end
    end
    for _, item in ipairs(items) do
        segments[#segments + 1] = { col = column(item.col), lines = item.lines }
        height = math.max(height, #item.lines)
    end
    table.sort(segments, function(a, b)
        return a.col < b.col
    end)

    local result = {} ---@type render.md.mark.Line[]
    for i = 1, height do
        local line = context.config:line()
        for _, segment in ipairs(segments) do
            local part = segment.line or segment.lines[i]
            if part then
                line:pad(segment.col - line:width(), background)
                line:extend(part)
            end
        end
        if background then
            line:pad(full - line:width(), background)
        end
        result[#result + 1] = line:get()
    end
    return result
end

return M
