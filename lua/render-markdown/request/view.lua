local Node = require('render-markdown.lib.node')
local env = require('render-markdown.lib.env')
local interval = require('render-markdown.lib.interval')
local log = require('render-markdown.core.log')

---@class render.md.request.View
---@field private buf integer
---@field private ranges render.md.Range[]
local View = {}
View.__index = View

---@param buf integer
---@return render.md.request.View
function View.new(buf)
    local self = setmetatable({}, View)
    self.buf = buf
    local ranges = {} ---@type render.md.Range[]
    for _, win in ipairs(env.buf.wins(buf)) do
        ranges[#ranges + 1] = env.range(buf, win, 10)
    end
    self.ranges = interval.coalesce(ranges)
    return self
end

---@return string
function View:__tostring()
    local ranges = {} ---@type string[]
    for _, range in ipairs(self.ranges) do
        ranges[#ranges + 1] = ('%d->%d'):format(range[1], range[2])
    end
    return ('[%s]'):format(table.concat(ranges, ','))
end

---@param win integer
---@return boolean
function View:contains(win)
    local rows = env.range(self.buf, win, 0)
    for _, range in ipairs(self.ranges) do
        if interval.contains(range, rows) then
            return true
        end
    end
    return false
end

---@param node TSNode
---@return boolean
function View:overlaps(node)
    local start_row, _, end_row = node:range()
    for _, range in ipairs(self.ranges) do
        if interval.overlap(range, { start_row, end_row }) then
            return true
        end
    end
    return false
end

---@param parser vim.treesitter.LanguageTree
---@param callback fun()
function View:parse(parser, callback)
    for _, range in ipairs(self.ranges) do
        parser:parse(range)
    end
    callback()
end

---@param root TSNode
---@param query vim.treesitter.Query
---@param callback fun(capture: string, node: render.md.Node)
function View:nodes(root, query, callback)
    self:query(root, query, function(id, ts_node)
        if not ts_node:has_error() then
            local capture = query.captures[id]
            local node = Node.new(self.buf, ts_node)
            log.node(capture, node)
            callback(capture, node)
        end
    end)
end

---@param root TSNode
---@param query vim.treesitter.Query
---@param callback fun(id: integer, node: TSNode, data: vim.treesitter.query.TSMetadata)
function View:query(root, query, callback)
    for _, range in ipairs(self.ranges) do
        local start, stop = range[1], range[2]
        for id, node, data in query:iter_captures(root, self.buf, start, stop) do
            callback(id, node, data)
        end
    end
end

---@param ns integer
---@param opts vim.api.keyset.get_extmarks
---@param callback fun(row: integer, col: integer, details: vim.api.keyset.extmark_details)
function View:extmarks(ns, opts, callback)
    local line_count = vim.api.nvim_buf_line_count(self.buf)
    if line_count == 0 then
        return
    end
    for _, range in ipairs(self.ranges) do
        local start_row = range[1]
        local stop_row = math.min(range[2] - 1, line_count - 1)
        if start_row <= stop_row then
            local marks = vim.api.nvim_buf_get_extmarks(
                self.buf,
                ns,
                { start_row, 0 },
                { stop_row, -1 },
                opts
            )
            for _, mark in ipairs(marks) do
                if mark[4] then
                    callback(mark[2], mark[3], mark[4])
                end
            end
        end
    end
end

return View
