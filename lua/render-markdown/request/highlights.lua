local interval = require('render-markdown.lib.interval')
local foreign = require('render-markdown.lib.foreign')
local str = require('render-markdown.lib.str')

---@class render.md.request.highlights.Line
---@field hidden boolean
---@field conceals render.md.request.highlights.Conceal[]
---@field groups render.md.request.highlights.Group[]
---@field inserts render.md.request.highlights.Insert[]

---@class render.md.request.highlights.Entry
---@field hidden? boolean
---@field conceal? render.md.request.highlights.Conceal
---@field group? render.md.request.highlights.Group
---@field insert? render.md.request.highlights.Insert

---@class render.md.request.highlights.Insert
---@field col integer
---@field line render.md.mark.Line

---@class render.md.request.highlights.Conceal: render.md.Range
---@field replacement string
---@field blocks integer

---@class render.md.request.highlights.Group: render.md.Range
---@field priority integer
---@field highlight render.md.mark.Hl

---@class render.md.request.Highlights
---@field private buf integer
---@field private view render.md.request.View
---@field private computed boolean
---@field private lines table<integer, render.md.request.highlights.Line>
local Highlights = {}
Highlights.__index = Highlights

---@param buf integer
---@param view render.md.request.View
---@return render.md.request.Highlights
function Highlights.new(buf, view)
    local self = setmetatable({}, Highlights)
    self.buf = buf
    self.view = view
    self.computed = false
    self.lines = {}
    return self
end

---@param row integer
---@param entry render.md.request.highlights.Entry
function Highlights:add(row, entry)
    if not self.lines[row] then
        self.lines[row] = {
            hidden = false,
            conceals = {},
            groups = {},
            inserts = {},
        }
    end
    local line = self.lines[row]
    if entry.hidden then
        line.hidden = entry.hidden
    end
    if entry.conceal then
        if interval.valid(entry.conceal, true) then
            line.conceals[#line.conceals + 1] = entry.conceal
            line.conceals = Highlights.coalesce_conceals(line.conceals)
        end
    end
    if entry.group then
        if interval.valid(entry.group, true) then
            line.groups[#line.groups + 1] = entry.group
            table.sort(line.groups, function(a, b)
                if a.priority ~= b.priority then
                    return a.priority < b.priority
                else
                    return a.highlight < b.highlight
                end
            end)
        end
    end
    if entry.insert then
        line.inserts[#line.inserts + 1] = entry.insert
    end
end

---Width of inline virtual text other plugins insert into body.
---@param body render.md.node.Body
---@return integer
function Highlights:inserted(body)
    local result = 0
    for _, insert in ipairs(self:line(body.start_row).inserts) do
        if insert.col >= body.start_col and insert.col < body.end_col then
            result = result + str.line_width(insert.line)
        end
    end
    return result
end

---@private
---@param conceals render.md.request.highlights.Conceal[]
---@return render.md.request.highlights.Conceal[]
function Highlights.coalesce_conceals(conceals)
    interval.sort(conceals)
    local result = {} ---@type render.md.request.highlights.Conceal[]
    result[#result + 1] = conceals[1]
    for i = 2, #conceals do
        local conceal, last = conceals[i], result[#result]
        if conceal[1] < last[2] then
            last[2] = math.max(last[2], conceal[2])
        elseif conceal[1] == last[2] then
            last[2] = conceal[2]
            last.replacement = last.replacement .. conceal.replacement
            last.blocks = last.blocks + conceal.blocks
        else
            result[#result + 1] = conceal
        end
    end
    return result
end

---@param row integer
---@return render.md.request.highlights.Line
function Highlights:line(row)
    if not self.computed then
        self.computed = true
        self:compute()
    end
    local line = self.lines[row]
    if not line then
        line = { hidden = false, conceals = {}, groups = {}, inserts = {} }
    end
    return line
end

---Cached row level implementation of vim.treesitter.get_captures_at_pos
---@private
function Highlights:compute()
    self:extmarks()
    if not vim.treesitter.highlighter.active[self.buf] then
        return
    end
    local parser = vim.treesitter.get_parser(self.buf)
    if not parser then
        return
    end
    parser:for_each_tree(function(tree, language_tree)
        self:tree(language_tree:lang(), tree:root())
    end)
end

---@private
function Highlights:extmarks()
    local ns = require('render-markdown.core.ui').ns
    for _, range in ipairs(self.view:rows()) do
        for _, mark in ipairs(foreign.get(self.buf, ns, range)) do
            if mark.conceal then
                self:add(mark.row, {
                    conceal = {
                        mark.col,
                        mark.end_col,
                        replacement = mark.conceal,
                        blocks = 1,
                    },
                })
            end
            if mark.line then
                self:add(mark.row, {
                    insert = { col = mark.col, line = mark.line },
                })
            end
        end
    end
end

---@private
---@param language string
---@param root TSNode
function Highlights:tree(language, root)
    if not self.view:overlaps(root) then
        return
    end
    if not vim.tbl_contains({ 'markdown', 'markdown_inline' }, language) then
        return
    end
    local query = vim.treesitter.query.get(language, 'highlights')
    if not query then
        return
    end
    self.view:query(root, query, function(id, node, data)
        local row, start_col, _, end_col = Highlights.range(id, data, node)
        if data.conceal_lines then
            self:add(row, { hidden = true })
        end
        if data.conceal then
            self:add(row, {
                conceal = {
                    start_col,
                    end_col,
                    replacement = data.conceal,
                    blocks = 1,
                },
            })
        end
        self:add(row, {
            group = {
                start_col,
                end_col,
                priority = Highlights.priority(id, data),
                highlight = '@' .. query.captures[id] .. '.' .. language,
            },
        })
    end)
end

---@private
---@param id integer
---@param data vim.treesitter.query.TSMetadata
---@param node TSNode
---@return integer, integer, integer, integer
function Highlights.range(id, data, node)
    local range = (data[id] or {}).range or data.range or { node:range() }
    local offset = (data[id] or {}).offset or data.offset or { 0, 0, 0, 0 }
    return range[1] + tonumber(offset[1]),
        range[2] + tonumber(offset[2]),
        range[3] + tonumber(offset[3]),
        range[4] + tonumber(offset[4])
end

---@private
---@param id integer
---@param data vim.treesitter.query.TSMetadata
---@return integer
function Highlights.priority(id, data)
    return tonumber((data[id] or {}).priority or data.priority) or 100
end

return Highlights
