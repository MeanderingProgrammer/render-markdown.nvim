local Base = require('render-markdown.render.base')
local str = require('render-markdown.lib.str')

---@class render.md.indent.Data
---@field level integer
---@field level_change integer

---@class render.md.render.Section: render.md.Render
---@field private config render.md.indent.Config
---@field private data render.md.indent.Data
local Render = setmetatable({}, Base)
Render.__index = Render

---@protected
---@return boolean
function Render:setup()
    self.config = self.context.config.indent
    if not self.config.enabled then
        return false
    end
    local current_level = self.node:level(false)
    local parent_level = math.max(self.node:level(true), self.config.skip_level)
    local level_change = current_level - parent_level
    -- nothing to do if there is not a change in level
    if level_change <= 0 then
        return false
    end
    self.data = {
        level = current_level,
        level_change = level_change,
    }
    return true
end

---@protected
function Render:run()
    local start_row = math.max(self.node.start_row + self:start_below(), 0)
    local end_row = self.node.end_row - 1 - self:end_above()
    -- each level stacks inline marks so we only add changes in level
    local level_change = self.data.level_change
    local outer = self.config.outer_icon
    local line = self:indent():line(false, level_change)
    local above, nested = line, line
    local nested_row = end_row + 1
    if outer then
        above = self:indent():line(false, level_change, '')
        nested = self:indent():line(false, level_change, outer)
        nested_row = self:nested_row()
    end
    for row = start_row, end_row do
        local current = line
        if row < self.node.start_row then
            current = above
        elseif row >= nested_row then
            current = nested
        end
        self.marks:add(self.config, 'indent', row, 0, {
            -- marks in the same position are ordered by priority
            priority = self.config.priority + self.data.level,
            virt_text = current:get(),
            virt_text_pos = 'inline',
        })
    end
end

---@private
---@return integer
function Render:nested_row()
    -- nested sections are always last, include empty lines above the first one
    local nested = self.node:child('section')
    if not nested then
        return self.node.end_row
    end
    local by = nested.start_row - self.node.start_row
    while self:empty('first', by - 1) do
        by = by - 1
    end
    return self.node.start_row + by
end

---@private
---@return integer
function Render:start_below()
    if self.config.skip_heading then
        -- exclude second line of current section if empty
        local empty = self:empty('first', 1)
        return empty and 2 or 1
    else
        -- include last line of previous section if empty
        -- skip if it is the only line in the previous section
        local empty = self:empty('above', 1)
        local only = self:section('above', 2)
        return (empty and not only) and -1 or 0
    end
end

---@private
---@return integer
function Render:end_above()
    -- exclude last line of current section if empty
    -- skip if it is the only line in the last nested section
    local empty = self:empty('last', 0)
    local only = self:section('last', 1)
    return (empty and not only) and 1 or 0
end

---@private
---@param position render.md.node.Position
---@param by integer
---@return boolean
function Render:empty(position, by)
    local _, line = self.node:line(position, by)
    return str.width(line) == 0
end

---@private
---@param position render.md.node.Position
---@param by integer
---@return boolean
function Render:section(position, by)
    local _, line = self.node:line(position, by)
    return line and str.char_count(line, '#') > 0 or false
end

return Render
