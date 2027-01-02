local list = require('render-markdown.lib.list')
local str = require('render-markdown.lib.str')

---@class render.md.Indent
---@field private context render.md.request.Context
---@field private config render.md.indent.Config
---@field private node render.md.Node
local Indent = {}
Indent.__index = Indent

---@param context render.md.request.Context
---@param node render.md.Node
---@return render.md.Indent
function Indent.new(context, node)
    local self = setmetatable({}, Indent)
    self.context = context
    self.config = context.config.indent
    self.node = node
    return self
end

---@param virtual boolean
---@param level? integer
---@param replace? string used instead of icon for the current section
---@return render.md.Line
function Indent:line(virtual, level, replace)
    -- virtual lines contain all levels, others only the change in level
    local last ---@type integer
    if virtual then
        level = self:level(level)
        last = self.config.skip_level + level
    else
        assert(level, 'level must be known for non-virtual lines')
        last = self.node:level(false)
    end
    local outer = self.config.outer_icon
    local current = outer and self.node:level(virtual)
    local levels = {} ---@type table<integer, boolean>
    if outer and virtual then
        levels = self.node:levels()
    end
    local line = self.context.config:line()
    for i = last - level + 1, last do
        local icon, highlight = self.config.icon, self.config.highlight
        if outer and i ~= current then
            -- heading levels can be skipped, those have no section
            icon = levels[i] and outer or ''
            highlight = self.config.outer_highlight
        elseif replace then
            icon = replace
            highlight = self.config.outer_highlight
        end
        line:text(icon, list.clamp(highlight, i))
        line:pad(self.config.per_level - str.width(icon))
    end
    return line
end

---@param level? integer
---@return integer
function Indent:size(level)
    return self.config.per_level * self:level(level)
end

---@private
---@param level? integer
---@return integer
function Indent:level(level)
    if not self.config.enabled then
        return 0
    end
    if not level then
        -- level is unknown, get it from parent section
        level = self.node:level(true)
    else
        -- level is known, must be a heading
        if self.config.skip_heading then
            -- account for ability to skip indenting headings
            local parent = self.node:parent('section')
            level = parent and parent:level(true) or 0
        end
    end
    return math.max(level - self.config.skip_level, 0)
end

return Indent
