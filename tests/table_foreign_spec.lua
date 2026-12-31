---@module 'luassert'

local util = require('tests.util')

describe('table with other plugins marks', function()
    local ns = vim.api.nvim_create_namespace('foreign')

    ---another plugin replaces $x^2$ with two cells, as snacks.nvim does with an image
    local function image()
        vim.api.nvim_buf_set_extmark(0, ns, 3, 2, {
            end_col = 7,
            conceal = '',
            invalidate = true,
            virt_text = { { 'XX', 'Normal' } },
            virt_text_pos = 'inline',
        })
    end

    ---an ordinary update, as on CursorMoved, not a forced one
    local function update()
        local buf = vim.api.nvim_get_current_buf()
        require('render-markdown.api').render({ buf = buf, force = false })
        vim.wait(0)
    end

    before_each(function()
        util.setup.text({
            '',
            '| A | B |',
            '| - | - |',
            '| $x^2$ | y |',
            '',
        }, { pipe_table = { cell = 'padded' } })
    end)

    it('relays out when a mark arrives after the first render', function()
        image()
        update()
        util.assert_screen({
            '┌────┬───┐',
            '│ A  │ B │',
            '├────┼───┤',
            '│ XX │ y │',
            '└────┴───┘',
        })
    end)

    it('relays out for a change inside the debounce', function()
        image()
        update()
        vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
        update()
        vim.wait(300)
        util.assert_screen({
            '┌───────┬───┐',
            '│ A     │ B │',
            '├───────┼───┤',
            '│ $x^2$ │ y │',
            '└───────┴───┘',
        })
    end)

    it('ignores a mark whose text was deleted', function()
        image()
        update()
        vim.api.nvim_buf_set_text(0, 3, 2, 3, 7, { 'ab' })
        update()
        util.assert_screen({
            '┌────┬───┐',
            '│ A  │ B │',
            '├────┼───┤',
            '│ ab │ y │',
            '└────┴───┘',
        })
    end)
end)
