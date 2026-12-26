---@module 'luassert'

local util = require('tests.util')

describe('heading', function()
    local lines = {
        '',
        '# Head 1',
        '',
        '## Head 2',
        '### H3',
        '#### H4',
        '',
        '  ##### Head 5',
        '',
        '###### Head 6',
        '',
        'Ext Heading',
        '===',
        '',
        'Ext Heading 2',
        'Ext Heading 2 Line 2',
        '---',
        '',
        '> # Nested Heading',
    }

    it('default', function()
        util.setup.text(lines, {
            heading = {},
        })
        util.assert_screen({
            '',
            '󰫎 󰲡 Head 1',
            '',
            '󰫎  󰲣 Head 2',
            '󰫎   󰲥 H3',
            '󰫎    󰲧 H4',
            '',
            '󰫎       󰲩 Head 5',
            '',
            '󰫎      󰲫 Head 6',
            '',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '',
            '󰫎 ▋ 󰲡 Nested Heading',
        })
    end)

    it('border', function()
        util.setup.text(lines, {
            heading = { border = true },
        })
        util.assert_screen({
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 󰲡 Head 1',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎  󰲣 Head 2',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎   󰲥 H3',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎    󰲧 H4',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎       󰲩 Head 5',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎      󰲫 Head 6',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 ▋ 󰲡 Nested Heading',
            '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
        })
    end)

    it('border block', function()
        util.setup.text(lines, {
            heading = { border = true, width = 'block' },
        })
        util.assert_screen({
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲡 Head 1',
            '  ▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎  󰲣 Head 2',
            '  ▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄',
            '󰫎   󰲥 H3',
            '  ▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄',
            '󰫎    󰲧 H4',
            '  ▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎       󰲩 Head 5',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎      󰲫 Head 6',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 ▋ 󰲡 Nested Heading',
            '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
        })
    end)

    it('inline', function()
        util.setup.text(lines, {
            heading = { position = 'inline' },
        })
        util.assert_screen({
            '',
            '󰫎 󰲡 Head 1',
            '',
            '󰫎 󰲣 Head 2',
            '󰫎 󰲥 H3',
            '󰫎 󰲧 H4',
            '',
            '󰫎 󰲩 Head 5',
            '',
            '󰫎 󰲫 Head 6',
            '',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '',
            '󰫎 ▋ 󰲡 Nested Heading',
        })
    end)

    it('block border virtual', function()
        util.setup.text(lines, {
            heading = { width = 'block', border = true, border_virtual = true },
        })
        util.assert_screen({
            '',
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲡 Head 1',
            '  ▀▀▀▀▀▀▀▀',
            '',
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎  󰲣 Head 2',
            '  ▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄',
            '󰫎   󰲥 H3',
            '  ▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄',
            '󰫎    󰲧 H4',
            '  ▀▀▀▀▀▀▀',
            '',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎       󰲩 Head 5',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '',
            '  ▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎      󰲫 Head 6',
            '  ▀▀▀▀▀▀▀▀▀▀▀▀▀',
            '',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '',
            '    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 ▋ 󰲡 Nested Heading',
            '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
        })
    end)

    it('block border inline', function()
        util.setup.text(lines, {
            heading = { width = 'block', border = true, position = 'inline' },
        })
        util.assert_screen({
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲡 Head 1',
            '  ▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲣 Head 2',
            '  ▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄',
            '󰫎 󰲥 H3',
            '  ▀▀▀▀',
            '  ▄▄▄▄',
            '󰫎 󰲧 H4',
            '  ▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲩 Head 5',
            '  ▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄',
            '󰫎 󰲫 Head 6',
            '  ▀▀▀▀▀▀▀▀',
            '󰫎 󰲡 Ext Heading',
            '',
            '󰫎 󰲣 Ext Heading 2',
            '    Ext Heading 2 Line 2',
            '    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 ▋ 󰲡 Nested Heading',
            '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
        })
    end)

    it('right', function()
        util.setup.text(lines, {
            heading = { position = 'right' },
        })
        util.assert_screen({
            '',
            '󰫎 Head 1 󰲡',
            '',
            '󰫎 Head 2 󰲣',
            '󰫎 H3 󰲥',
            '󰫎 H4 󰲧',
            '',
            '󰫎 Head 5 󰲩',
            '',
            '󰫎 Head 6 󰲫',
            '',
            '󰫎 Ext Heading 󰲡',
            '',
            '󰫎 Ext Heading 2 󰲣',
            '  Ext Heading 2 Line 2',
            '',
            '󰫎 ▋ Nested Heading 󰲡',
        })
    end)

    it('block border right', function()
        util.setup.text(lines, {
            heading = { width = 'block', border = true, position = 'right' },
        })
        util.assert_screen({
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎 Head 1 󰲡',
            '  ▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎 Head 2 󰲣',
            '  ▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄',
            '󰫎 H3 󰲥',
            '  ▀▀▀▀▀',
            '  ▄▄▄▄▄',
            '󰫎 H4 󰲧',
            '  ▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎 Head 5 󰲩',
            '  ▀▀▀▀▀▀▀▀▀',
            '  ▄▄▄▄▄▄▄▄▄',
            '󰫎 Head 6 󰲫',
            '  ▀▀▀▀▀▀▀▀▀',
            '󰫎 Ext Heading 󰲡',
            '',
            '󰫎 Ext Heading 2 󰲣',
            '  Ext Heading 2 Line 2',
            '    ▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄',
            '󰫎 ▋ Nested Heading 󰲡',
            '    ▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀',
        })
    end)

    it('margin', function()
        util.setup.text(lines, {
            heading = { left_margin = 0.5 },
        })
        util.assert_screen({
            '',
            '󰫎                                     󰲡 Head 1',
            '',
            '󰫎                                      󰲣 Head 2',
            '󰫎                                        󰲥 H3',
            '󰫎                                         󰲧 H4',
            '',
            '󰫎                                        󰲩 Head 5',
            '',
            '󰫎                                        󰲫 Head 6',
            '',
            '󰫎                                   󰲡 Ext Heading',
            '',
            '󰫎                              󰲣 Ext Heading 2',
            '                                 Ext Heading 2 Line 2',
            '',
            '󰫎 ▋                                 󰲡 Nested Heading',
        })
    end)

    it('eol', function()
        util.setup.text(lines, {
            heading = { position = 'eol' },
        })
        util.assert_screen({
            '',
            '󰫎 Head 1                                                                      󰲡',
            '',
            '󰫎 Head 2                                                                      󰲣',
            '󰫎 H3                                                                          󰲥',
            '󰫎 H4                                                                          󰲧',
            '',
            '󰫎 Head 5                                                                      󰲩',
            '',
            '󰫎 Head 6                                                                      󰲫',
            '',
            '󰫎 Ext Heading                                                                 󰲡',
            '',
            '󰫎 Ext Heading 2                                                               󰲣',
            '  Ext Heading 2 Line 2',
            '',
            '󰫎 ▋ Nested Heading                                                            󰲡',
        })
    end)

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
end)
