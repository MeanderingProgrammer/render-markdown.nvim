---@module 'luassert'

local util = require('tests.util')

describe('html', function()
    it('comment', function()
        util.setup.text({ '<!-- comment -->' })
        local marks = util.marks()
        marks:add({ 0, 0 }, { 0, 16 }, util.conceal())
        util.assert_view(marks, { '' })
    end)
end)
