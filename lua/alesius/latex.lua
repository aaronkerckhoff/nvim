-- Helpers shared by the LaTeX snippets in LuaSnip/tex/.
local ls = require("luasnip")
local sn, i = ls.snippet_node, ls.insert_node
local make_condition = require("luasnip.extras.conditions").make_condition
local expand_conds = require("luasnip.extras.conditions.expand")

local M = {}

local function in_mathzone()
    return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

M.in_math = make_condition(in_mathzone)
M.in_text = make_condition(function() return not in_mathzone() end)
M.line_begin = expand_conds.line_begin

-- Like wordTrig, but also refuses to expand right after a backslash,
-- so commands typed by hand (e.g. \sin, \cvec) are left alone.
M.not_after_command = expand_conds.trigger_not_preceded_by("[%w_\\]")

-- Snippets, die markierten Text umschließen (markieren, <Tab>, Trigger), sollen
-- direkt nach dem Ausschneiden immer auslösen, auch wenn davor ein Buchstabe steht.
local selection_pending = make_condition(function() return vim.b.LUASNIP_SELECT_RAW ~= nil end)
M.word_or_selection = M.not_after_command + selection_pending

-- Dynamic node body: the text cut with <Tab> in visual mode, or an empty insert.
function M.visual(_, parent)
    local selection = parent.snippet.env.LS_SELECT_RAW
    return sn(nil, #selection > 0 and i(1, selection) or i(1))
end

-- Trigger engine for "/": captures the numerator in front of it, either a
-- balanced (...) group or an atom like 2, x, \pi, x_1, a^{12}.
local atom_patterns = {
    "%d*\\?%a+[_^]{%d+}$",
    "%d*\\?%a+[_^]%d$",
    "%d*\\?%a+$",
    "%d+$",
}

local function numerator_matcher(line)
    if line:sub(-1) ~= "/" then
        return nil
    end
    local body = line:sub(1, -2)

    if body:sub(-1) == ")" then
        local depth = 0
        for pos = #body, 1, -1 do
            local char = body:sub(pos, pos)
            if char == ")" then depth = depth + 1 end
            if char == "(" then depth = depth - 1 end
            if depth == 0 then
                return body:sub(pos) .. "/", { body:sub(pos + 1, -2) }
            end
        end
        return nil
    end

    for _, pattern in ipairs(atom_patterns) do
        local atom = body:match(pattern)
        if atom then
            return atom .. "/", { atom }
        end
    end
    return nil
end

function M.numerator_engine()
    return numerator_matcher
end

return M
