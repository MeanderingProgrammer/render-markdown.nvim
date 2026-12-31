---@class render.md.foreign.Mark
---@field row integer
---@field col integer
---@field end_col integer
---@field conceal? string
---@field line? render.md.mark.Line

---Rows another plugin wants drawn below its inline text at row, col.
---@class render.md.foreign.Rows
---@field row integer
---@field col integer
---@field lines render.md.mark.Line[]

---Conceals and inline virtual text other plugins place, e.g. snacks.nvim
---drawing $x^2$ as an image: they change what a row shows and so its width.
---@class render.md.Foreign
local M = {}

---@param buf integer
---@param ns integer own namespace, skipped
---@param range render.md.Range
---@return render.md.foreign.Mark[]
function M.get(buf, ns, range)
    local result = {} ---@type render.md.foreign.Mark[]
    local extmarks = vim.api.nvim_buf_get_extmarks(
        buf,
        -1,
        { range[1], 0 },
        { range[2], -1 },
        { details = true }
    )
    for _, extmark in ipairs(extmarks) do
        local row, col = extmark[2], extmark[3]
        local details = extmark[4] or {}
        if details.ns_id ~= ns and not details.invalid then
            local end_row = details.end_row or row
            local inline = details.virt_text_pos == 'inline'
            local line = inline and details.virt_text or nil
            for r = row, details.conceal and end_row or row do
                local first, last = r == row, r == end_row
                if details.conceal or line then
                    result[#result + 1] = {
                        row = r,
                        col = first and col or 0,
                        end_col = last and (details.end_col or col)
                            or vim.v.maxcol,
                        conceal = details.conceal,
                        line = first and line or nil,
                    }
                end
            end
        end
    end
    return result
end

---@param buf integer
---@return table<integer, render.md.foreign.Rows[]> by row, sorted by col
function M.rows(buf)
    local result = {} ---@type table<integer, render.md.foreign.Rows[]>
    local rows = require('render-markdown.state').inline_rows(buf)
    table.sort(rows, function(a, b)
        return a.col < b.col
    end)
    for _, item in ipairs(rows) do
        result[item.row] = result[item.row] or {}
        table.insert(result[item.row], item)
    end
    return result
end

---@param marks render.md.foreign.Mark[]
---@param rows table<integer, render.md.foreign.Rows[]>
---@return string
function M.signature(marks, rows)
    local parts = {} ---@type string[]
    for row, items in pairs(rows) do
        for _, item in ipairs(items) do
            parts[#parts + 1] = ('%d:%d:%d:%s'):format(
                row,
                item.col,
                #item.lines,
                item.lines[1][1][1]
            )
        end
    end
    table.sort(parts)
    for _, mark in ipairs(marks) do
        local text = {} ---@type string[]
        for _, chunk in ipairs(mark.line or {}) do
            text[#text + 1] = chunk[1]
        end
        parts[#parts + 1] = ('%d:%d:%d:%s:%s'):format(
            mark.row,
            mark.col,
            mark.end_col,
            mark.conceal or '-',
            table.concat(text)
        )
    end
    return table.concat(parts, '\n')
end

return M
