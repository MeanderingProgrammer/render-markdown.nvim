---@module 'luassert'

local util = require('tests.util')

describe('rows below inline text of other plugins', function()
    local ns = vim.api.nvim_create_namespace('foreign')

    ---@type { id: integer, lines: render.md.mark.Line[], hidden?: boolean }[]
    local images = {}

    ---another plugin draws the text at row, col as an image width cells wide
    ---and height rows tall, as snacks.nvim does: first row inline, rest published
    ---@param row integer
    ---@param find string
    ---@param width integer
    ---@param height integer
    local function image(row, find, width, height)
        local text = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]
        local start_col, end_col = text:find(find, 1, true)
        local id = vim.api.nvim_buf_set_extmark(0, ns, row, start_col - 1, {
            end_col = end_col,
            conceal = '',
            invalidate = true,
            virt_text = { { ('1'):rep(width), 'Normal' } },
            virt_text_pos = 'inline',
        })
        local lines = {} ---@type render.md.mark.Line[]
        for i = 2, height do
            lines[#lines + 1] = { { tostring(i):rep(width), 'Normal' } }
        end
        images[#images + 1] = { id = id, lines = lines }
    end

    ---@return render.md.foreign.Rows[]
    local function inline_rows()
        local result = {} ---@type render.md.foreign.Rows[]
        for _, item in ipairs(images) do
            local mark = vim.api.nvim_buf_get_extmark_by_id(0, ns, item.id, {
                details = true,
            })
            local shown = mark[1] and not mark[3].invalid and not item.hidden
            if shown and #item.lines > 0 then
                result[#result + 1] = {
                    row = mark[1],
                    col = mark[2],
                    lines = item.lines,
                }
            end
        end
        return result
    end

    ---an ordinary update, as on CursorMoved, not a forced one
    local function update()
        local buf = vim.api.nvim_get_current_buf()
        require('render-markdown.api').render({ buf = buf, force = false })
        vim.wait(0)
    end

    ---@param lines string[]
    ---@param opts? render.md.UserConfig
    local function setup(lines, opts)
        images = {}
        opts = opts or {}
        opts.inline_rows = inline_rows
        opts.debounce = 0
        util.setup.text(lines, opts)
    end

    it('paragraph row after concealed text and a link', function()
        setup({
            '**bold** and [link](http://a.b) then $\\frac{a}{b}$ end',
            'next',
        })
        image(0, '$\\frac{a}{b}$', 2, 2)
        update()
        util.assert_screen({
            'bold and 󰖟 link then 11 end',
            '                     22',
            'next',
        })
    end)

    it('two images on one row share the extra rows', function()
        setup({ 'a $x$ b $y$ c $z$ d', 'next' })
        image(0, '$x$', 2, 2)
        image(0, '$y$', 3, 3)
        image(0, '$z$', 1, 1)
        update()
        util.assert_screen({
            'a 11 b 111 c 1 d',
            '  22   222',
            '       333',
            'next',
        })
    end)

    it('table row is as tall as its tallest image', function()
        setup({
            '',
            '| A | B | C |',
            '| - | - | - |',
            '| a $x$ | y | $z$ b |',
            '| p | q | r |',
            '',
        }, { pipe_table = { cell = 'padded' } })
        image(3, '$x$', 2, 2)
        image(3, '$z$', 3, 3)
        update()
        util.assert_screen({
            '┌──────┬───┬───────┐',
            '│ A    │ B │ C     │',
            '├──────┼───┼───────┤',
            '│ a 11 │ y │ 111 b │',
            '│   22 │   │ 222   │',
            '│      │   │ 333   │',
            '│ p    │ q │ r     │',
            '└──────┴───┴───────┘',
        })
    end)

    it('table row with one two row image', function()
        setup({
            '',
            '| A | B |',
            '| - | - |',
            '| $\\tfrac12$ | y |',
            '',
        }, { pipe_table = { cell = 'padded' } })
        image(3, '$\\tfrac12$', 1, 2)
        update()
        util.assert_screen({
            '┌───┬───┐',
            '│ A │ B │',
            '├───┼───┤',
            '│ 1 │ y │',
            '│ 2 │   │',
            '└───┴───┘',
        })
    end)

    it('list item and quote keep their prefix', function()
        setup({
            '- item $x$ end',
            '',
            '> quote $y$ end',
            '> more',
        })
        image(0, '$x$', 2, 2)
        image(2, '$y$', 2, 2)
        update()
        util.assert_screen({
            '● item 11 end',
            '       22',
            '',
            '▋ quote 11 end',
            '▋       22',
            '▋ more',
        })
    end)

    it('heading keeps its background', function()
        setup({ '# Head $x$ end', '', 'text' })
        image(0, '$x$', 2, 2)
        update()
        util.assert_screen({
            '󰫎 󰲡 Head 11 end',
            '         22',
            '',
            '  text',
        })
        local marks = vim.api.nvim_buf_get_extmarks(
            0,
            require('render-markdown.core.ui').ns,
            0,
            -1,
            { details = true }
        )
        local below = nil ---@type render.md.mark.Line?
        for _, mark in ipairs(marks) do
            below = mark[4].virt_lines and mark[4].virt_lines[1] or below
        end
        assert.same({
            { (' '):rep(7), 'RenderMarkdownH1Bg' },
            { '22', 'Normal' },
            { (' '):rep(vim.o.columns - 9), 'RenderMarkdownH1Bg' },
        }, below)
    end)

    it('hidden image has no rows, shown again it has', function()
        setup({ 'a $x$ b', 'next' })
        image(0, '$x$', 2, 2)
        update()
        util.assert_screen({ 'a 11 b', '  22', 'next' })

        images[1].hidden = true
        vim.api.nvim_buf_del_extmark(0, ns, images[1].id)
        update()
        util.assert_screen({ 'a $x$ b', 'next' })

        images = {}
        image(0, '$x$', 2, 2)
        update()
        util.assert_screen({ 'a 11 b', '  22', 'next' })
    end)

    it('cursor row shows no rows of its own', function()
        setup({ 'a $x$ b', 'next' }, { anti_conceal = { enabled = true } })
        image(0, '$x$', 2, 2)
        vim.api.nvim_win_set_cursor(0, { 2, 0 })
        update()
        util.assert_screen({ 'a 11 b', '  22', 'next' })

        vim.api.nvim_win_set_cursor(0, { 1, 0 })
        update()
        util.assert_screen({ 'a 11 b', 'next' })

        vim.api.nvim_win_set_cursor(0, { 2, 0 })
        update()
        util.assert_screen({ 'a 11 b', '  22', 'next' })
    end)

    it('rows go when the text is deleted', function()
        setup({
            'a $x$ b',
            '',
            '| A | B |',
            '| - | - |',
            '| $z$ | y |',
            '',
        }, { pipe_table = { cell = 'padded' } })
        image(0, '$x$', 2, 2)
        image(4, '$z$', 2, 2)
        update()
        util.assert_screen({
            'a 11 b',
            '  22',
            '┌────┬───┐',
            '│ A  │ B │',
            '├────┼───┤',
            '│ 11 │ y │',
            '│ 22 │   │',
            '└────┴───┘',
        })

        vim.api.nvim_buf_set_text(0, 0, 2, 0, 5, { 'x' })
        vim.api.nvim_buf_set_text(0, 4, 2, 4, 5, { 'z' })
        update()
        util.assert_screen({
            'a x b',
            '┌───┬───┐',
            '│ A │ B │',
            '├───┼───┤',
            '│ z │ y │',
            '└───┴───┘',
        })
    end)

    it('counts text another plugin hides across a line break', function()
        setup({ 'then $a', '=0$ does $x$ end', 'next' })
        vim.api.nvim_buf_set_extmark(0, ns, 0, 5, {
            end_row = 1,
            end_col = 3,
            conceal = '',
            virt_text = { { '1111', 'Normal' } },
            virt_text_pos = 'inline',
        })
        image(1, '$x$', 2, 2)
        update()
        util.assert_screen({
            'then 1111',
            ' does 11 end',
            '      22',
            'next',
        })
    end)
end)
