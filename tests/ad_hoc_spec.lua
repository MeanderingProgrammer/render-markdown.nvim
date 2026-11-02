---@module 'luassert'

local util = require('tests.util')

describe('ad hoc', function()
    it('setext', function()
        util.setup.text({
            'Heading 2 Line 1',
            'Heading 2 Line 2',
            '---',
        })
        local marks = util.marks()
        marks:add(0, 0, util.heading.sign(2))
        marks:add(0, 0, {
            virt_text = { { '󰲣 ', 'RmH2:RmH2Bg' } },
            virt_text_pos = 'inline',
        })
        marks:add({ 0, 1 }, { 0, 0 }, util.heading.bg(2))
        marks:add(1, 0, {
            virt_text = { { '  ', 'RmH2:RmH2Bg' } },
            virt_text_pos = 'inline',
        })
        marks:add({ 1, 2 }, { 0, 0 }, util.heading.bg(2))
        marks:add(2, 0, {
            virt_text = { { '  ', 'RmH2:RmH2Bg' } },
            virt_text_pos = 'inline',
        })
        marks:add({ 2, 2 }, { 0, 3 }, util.conceal())
        marks:add({ 2, 2 }, { 0, 3 }, util.conceal_lines())
        marks:add({ 2, 3 }, { 0, 0 }, util.heading.bg(2))
        util.assert_view(marks, {
            '󰫎 󰲣 Heading 2 Line 1',
            '    Heading 2 Line 2',
        })
    end)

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

    it('html comment', function()
        util.setup.text({ '<!-- comment -->' })
        local marks = util.marks()
        marks:add({ 0, 0 }, { 0, 16 }, util.conceal())
        util.assert_view(marks, { '' })
    end)

    it('update skipped while debouncing', function()
        util.setup.text({ '# Heading' })
        -- the first edit renders and starts the debounce, the second arrives during it
        for _, line in ipairs({ '## Heading', '### Heading' }) do
            vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
            vim.api.nvim_exec_autocmds('TextChanged', { buffer = 0 })
            vim.wait(20)
        end
        vim.wait(200)
        util.assert_screen({ '󰫎   󰲥 Heading' })
    end)
end)
