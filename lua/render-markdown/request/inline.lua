local compat = require('render-markdown.lib.compat')
local str = require('render-markdown.lib.str')

local own_ns = vim.api.nvim_create_namespace('render-markdown.nvim')

---@class render.md.request.inline.Value
---@field col integer
---@field line render.md.mark.Line

---@class render.md.request.Inline
---@field private values table<integer, render.md.request.inline.Value[]>
local Inline = {}
Inline.__index = Inline

---@param view render.md.request.View
---@return render.md.request.Inline
function Inline.new(view)
    local self = setmetatable({}, Inline)
    self.values = {}
    if compat.has_10 then
        local opts = { details = true, type = 'virt_text' }
        view:extmarks(-1, opts, function(row, col, details)
            if
                details.ns_id ~= own_ns
                and not details.invalid
                and details.virt_text_pos == 'inline'
                and details.virt_text
            then
                self:add(row, { col = col, line = details.virt_text })
            end
        end)
    end
    return self
end

---@param row integer
---@param value render.md.request.inline.Value
function Inline:add(row, value)
    if #value.line == 0 then
        return
    end
    if not self.values[row] then
        self.values[row] = {}
    end
    local values = self.values[row]
    values[#values + 1] = value
end

---@param body render.md.node.Body
---@param include_end? boolean
---@return integer
function Inline:width(body, include_end)
    local result = 0
    for _, value in ipairs(self:get(body, include_end)) do
        result = result + str.line_width(value.line)
    end
    return result
end

---@param body render.md.node.Body
---@param include_end? boolean
---@return render.md.request.inline.Value[]
function Inline:get(body, include_end)
    local result = {} ---@type render.md.request.inline.Value[]
    local values = self.values[body.start_row] or {}
    for _, value in ipairs(values) do
        local end_col = body.end_col + (include_end and 1 or 0)
        if value.col >= body.start_col and value.col < end_col then
            result[#result + 1] = value
        end
    end
    return result
end

return Inline
