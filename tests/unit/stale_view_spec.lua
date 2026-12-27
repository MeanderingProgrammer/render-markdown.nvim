local View = require('render-markdown.request.view')

describe('stale views', function()
    it('skips old syntax nodes after the buffer changes', function()
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_set_current_buf(buf)
        vim.api.nvim_buf_set_lines(
            buf,
            0,
            -1,
            false,
            { '# Heading', '', 'paragraph', '', 'last line' }
        )

        local parser = vim.treesitter.get_parser(buf, 'markdown')
        local old_tree = parser:parse()[1]
        local query =
            vim.treesitter.query.parse('markdown', '(paragraph) @paragraph')
        local old_view = View.new(buf)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { 'replacement' })

        local paragraphs = {}
        local function capture(_, node)
            paragraphs[#paragraphs + 1] = node.text
        end
        old_view:nodes(old_tree:root(), query, capture)
        assert.same({}, paragraphs)

        local current_tree = parser:parse()[1]
        View.new(buf):nodes(current_tree:root(), query, capture)
        assert.same({ 'replacement\n' }, paragraphs)
        vim.api.nvim_buf_delete(buf, { force = true })
    end)
end)
