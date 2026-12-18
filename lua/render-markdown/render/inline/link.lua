local Base = require('render-markdown.render.base')
local Node = require('render-markdown.lib.node')

---@class render.md.inline.link.Data
---@field icon? render.md.mark.Text
---@field title? render.md.Node
---@field autolink boolean

---@class render.md.render.inline.Link: render.md.Render
---@field private config render.md.link.Config
---@field private data render.md.inline.link.Data
local Render = setmetatable({}, Base)
Render.__index = Render

---@protected
---@return boolean
function Render:setup()
    self.config = self.context.config.link
    if not self.config.enabled then
        return false
    end
    if self.node:descendant('shortcut_link') then
        return false
    end
    local icon = self:icon(self.node) ---@type render.md.mark.Text?
    local title = nil ---@type render.md.Node?
    local autolink = false
    if
        self.node.type == 'email_autolink'
        or self.node.type == 'uri_autolink'
    then
        autolink = true
    elseif self.node.type == 'image' then
        if icon and self:duplicate(icon) then
            icon = nil
        end
        title = self.node:child('link_title')
    elseif self.node.type == 'inline_link' then
        title = self.node:child('link_title')
    end
    self.data = { icon = icon, title = title, autolink = autolink }
    return true
end

---@private
---@param node render.md.Node
---@return render.md.mark.Text
function Render:icon(node)
    ---@type render.md.mark.Text
    local icon = { self.config.hyperlink, self.config.highlight }
    if node.type == 'email_autolink' then
        icon[1] = self.config.email
    elseif node.type == 'image' then
        icon[1] = self.config.image
        local destination = node:child('link_destination')
        if destination and self.config.image_custom then
            self.context.config:set_link_text(destination.text, icon)
        end
    elseif node.type == 'inline_link' then
        local destination = node:child('link_destination')
        if destination then
            self.context.config:set_link_text(destination.text, icon)
        end
    elseif node.type == 'uri_autolink' then
        local destination = node.text:sub(2, -2)
        self.context.config:set_link_text(destination, icon)
    end
    return icon
end

---@private
---@param icon render.md.mark.Text
---@return boolean
function Render:duplicate(icon)
    local text = self.node:get():parent()
    if not text or text:type() ~= 'link_text' then
        return false
    end
    local link = text:parent()
    if not link or link:has_error() then
        return false
    end
    local link_type = link:type()
    if link_type ~= 'inline_link' and link_type ~= 'full_reference_link' then
        return false
    end
    local text_node = Node.new(self.context.buf, text)
    if vim.trim(text_node.text) ~= self.node.text then
        return false
    end
    local link_node = Node.new(self.context.buf, link)
    return icon[1] == self:icon(link_node)[1]
end

---@protected
function Render:run()
    if self.data.icon then
        self.marks:start(self.config, 'link', self.node, {
            priority = 9000,
            hl_mode = 'combine',
            virt_text = { self.data.icon },
            virt_text_pos = 'inline',
        })
    end
    self.marks:over(self.config, 'link', self.data.title, {
        priority = 1000,
        hl_group = self.config.highlight_title,
    })
    if self.data.autolink and self.data.icon then
        self:hide(self.node.start_col, 1)
        self.marks:over(self.config, 'link', self.node, {
            priority = 1000,
            hl_group = self.data.icon[2],
        })
        self:hide(self.node.end_col - 1, 1)
    end
end

---@private
---@param col integer
---@param length integer
function Render:hide(col, length)
    self.marks:add(self.config, true, self.node.start_row, col, {
        end_col = col + length,
        conceal = '',
    })
end

return Render
