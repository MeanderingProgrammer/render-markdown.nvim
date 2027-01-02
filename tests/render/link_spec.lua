---@module 'luassert'

local util = require('tests.util')

describe('link', function()
    it('shortcut', function()
        util.setup.text({ '[Normal Shortcut]' })
        local marks = util.marks()
        util.assert_view(marks, { 'Normal Shortcut' })
    end)

    it('image', function()
        util.setup.text({ '![test](test.png)' })
        local marks = util.marks()
        marks:add(0, 0, util.link('image'))
        util.assert_view(marks, { '󰥶 test' })
    end)

    it('image with title', function()
        util.setup.text({ '![test](test.png "Title")' })
        local marks = util.marks()
        marks:add(0, 0, util.link('image'))
        marks:add({ 0, 0 }, { 17, 24 }, util.highlight('title'))
        util.assert_view(marks, { '󰥶 test "Title"' })
    end)

    it('email', function()
        util.setup.text({ '<test@example.com> Email' })
        local marks = util.marks()
        marks:add(0, 0, util.link('email'))
        marks:add({ 0, 0 }, { 0, 1 }, util.conceal())
        marks:add({ 0, 0 }, { 0, 18 }, util.highlight('link'))
        marks:add({ 0, 0 }, { 17, 18 }, util.conceal())
        util.assert_view(marks, { '󰀓 test@example.com Email' })
    end)

    it('bare url', function()
        util.setup.text({ '<http://www.github.com/> Bare URL' })
        local marks = util.marks()
        marks:add(0, 0, util.link('git'))
        marks:add({ 0, 0 }, { 0, 1 }, util.conceal())
        marks:add({ 0, 0 }, { 0, 24 }, util.highlight('link'))
        marks:add({ 0, 0 }, { 23, 24 }, util.conceal())
        util.assert_view(marks, { '󰊤 http://www.github.com/ Bare URL' })
    end)

    it('youtube', function()
        util.setup.text({
            '[Youtube Link](https://www.youtube.com/watch?v=dQw4w9WgXcQ)',
        })
        local marks = util.marks()
        marks:add(0, 0, util.link('youtube'))
        util.assert_view(marks, { '󰗃 Youtube Link' })
    end)

    it('nested link in description', function()
        util.setup.text({
            '[![CI](https://github.com)](https://github.com)',
            '![![CI](https://github.com)](https://github.com)',
            '![[CI](https://github.com)](https://github.com)',
        })
        local marks = util.marks()
        marks:add(0, 0, util.link('git'))
        marks:add(1, 0, util.link('git'))
        marks:add(2, 0, util.link('git'))
        util.assert_view(marks, {
            '󰊤 CI',
            '󰊤 CI',
            '󰊤 CI',
        })
    end)
end)
