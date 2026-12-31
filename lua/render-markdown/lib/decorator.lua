local Extmark = require('render-markdown.lib.extmark')
local compat = require('render-markdown.lib.compat')
local replacements = require('render-markdown.lib.replacements')

---@class render.md.Decorator
---@field private buf integer
---@field private timer uv.uv_timer_t
---@field private marks render.md.Extmark[]
---@field private generated render.md.Extmark[]
---@field private tick integer?
---@field private foreign string?
---@field private pending? fun() latest update held back by the debounce
---@field n integer
local Decorator = {}
Decorator.__index = Decorator

---@param buf integer
---@return render.md.Decorator
function Decorator.new(buf)
    local self = setmetatable({}, Decorator)
    self.buf = buf
    self.timer = assert(compat.uv.new_timer())
    self.marks = {}
    self.generated = {}
    self.tick = nil
    self.n = 0
    return self
end

---@return boolean
function Decorator:initial()
    return self.tick == nil
end

---@param foreign string other plugins' marks on the visible rows
---@return boolean
function Decorator:changed(foreign)
    return self.tick ~= self:get_tick() or self.foreign ~= foreign
end

---@return render.md.Extmark[]
function Decorator:get()
    local result = {} ---@type render.md.Extmark[]
    vim.list_extend(result, self.marks)
    vim.list_extend(result, self.generated)
    return result
end

---@param marks render.md.Extmark[]
---@param foreign string
function Decorator:set(marks, foreign)
    self.marks = marks
    self.tick = self:get_tick()
    self.foreign = foreign
    self.n = self.n + 1
end

---@param ns integer
function Decorator:clear(ns)
    for _, extmark in ipairs(self:get()) do
        extmark:hide(ns, self.buf)
    end
    self.generated = {}
end

---@param ns integer
---@param hide fun(extmark: render.md.Extmark): boolean
function Decorator:display(ns, hide)
    local visible = {} ---@type render.md.Mark[]
    for _, extmark in ipairs(self.marks) do
        if hide(extmark) then
            extmark:hide(ns, self.buf)
        else
            extmark:show(ns, self.buf)
            visible[#visible + 1] = extmark:get()
        end
    end

    local line_count = vim.api.nvim_buf_line_count(self.buf)
    local generated = replacements.resolve(visible, line_count)
    local current = {} ---@type render.md.Mark[]
    for _, extmark in ipairs(self.generated) do
        current[#current + 1] = extmark:get()
    end
    if vim.deep_equal(current, generated) then
        return
    end
    for _, extmark in ipairs(self.generated) do
        extmark:hide(ns, self.buf)
    end
    self.generated = {}
    for _, mark in ipairs(generated) do
        local extmark = Extmark.new(mark)
        extmark:show(ns, self.buf)
        self.generated[#self.generated + 1] = extmark
    end
end

---@param debounce boolean
---@param ms integer
---@param callback fun()
function Decorator:schedule(debounce, ms, callback)
    if not debounce or ms <= 0 then
        vim.schedule(callback)
        return
    end
    if self.timer:is_active() then
        self.pending = callback
    else
        vim.schedule(callback)
    end
    self.timer:start(ms, 0, function()
        local pending = self.pending
        self.pending = nil
        if pending then
            vim.schedule(pending)
        end
    end)
end

---@private
---@return integer
function Decorator:get_tick()
    return vim.api.nvim_buf_get_changedtick(self.buf)
end

return Decorator
