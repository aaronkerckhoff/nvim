-- Snippets that only expand inside math.
local ls = require("luasnip")
local s, t, i, f, d = ls.snippet, ls.text_node, ls.insert_node, ls.function_node, ls.dynamic_node
local fmta = require("luasnip.extras.fmt").fmta
local rep = require("luasnip.extras").rep
local tex = require("alesius.latex")

local math_cond = tex.in_math * tex.not_after_command
-- Autosnippet in math.
local m = ls.extend_decorator.apply(s, { snippetType = "autosnippet", condition = math_cond })
-- Same, but expands mid-word (for symbol triggers like -> or **).
local mi = ls.extend_decorator.apply(s, { snippetType = "autosnippet", condition = tex.in_math, wordTrig = false })
-- Autosnippet in math that wraps a cut selection (see tex.word_or_selection).
local mw = ls.extend_decorator.apply(s, { snippetType = "autosnippet", condition = tex.in_math * tex.word_or_selection, wordTrig = false })
-- Tab-triggered snippet in math.
local mt = ls.extend_decorator.apply(s, { condition = tex.in_math })

local function capture(n)
    return f(function(_, snip) return snip.captures[n] end)
end

-- Plain replacements: trigger -> LaTeX
local symbols = {
    ["=>"] = "\\implies", ["=<"] = "\\impliedby", ["iff"] = "\\iff",
    ["!="] = "\\neq ", ["<="] = "\\le ", [">="] = "\\ge ",
    [">>"] = "\\gg", ["<<"] = "\\ll", ["~~"] = "\\approx ",
    ["->"] = "\\to ", ["!>"] = "\\mapsto ", ["||"] = " \\mid ",
    ["**"] = "\\cdot ", ["xx"] = "\\times ", ["\\\\\\"] = "\\setminus ",
    ["~>"] = "\\curvearrowright ", ["<!"] = "\\triangleleft ", ["<>"] = "\\diamond ",
    ["ooo"] = "\\infty", ["lll"] = "\\ell", ["nabl"] = "\\nabla ",
    ["EE"] = "\\exists ", ["AA"] = "\\forall ",
    ["inn"] = "\\in ", ["notin"] = "\\notin ", ["cc"] = "\\subset ",
    ["Nn"] = "\\cap ", ["UU"] = "\\cup ", ["OO"] = "\\varnothing",
    ["NN"] = "\\N", ["ZZ"] = "\\Z", ["QQ"] = "\\Q", ["RR"] = "\\R", ["CC"] = "\\C",
    ["R_0+"] = "\\R_0^+",
    ["sr"] = "^2", ["cb"] = "^3", ["invs"] = "^{-1}", ["compl"] = "^{c}",
    ["xnn"] = "x_{n}", ["ynn"] = "y_{n}", ["xii"] = "x_{i}", ["yii"] = "y_{i}",
    ["xjj"] = "x_{j}", ["yjj"] = "y_{j}", ["xp1"] = "x_{n+1}", ["xmm"] = "x_{m}",
}

-- Logic, typed as words at a word start, e.g. and -> \land
local logic = {
    ["and"] = "\\land ", ["or"] = "\\lor ", ["neg"] = "\\neg ", ["xor"] = "\\oplus ", ["equiv"] = "\\equiv ",
}

-- Accents: "tld" -> \tilde{}, or after a letter or command: xtld -> \tilde{x}, \lambdatld -> \tilde{\lambda}
local accents = { bar = "overline", hat = "hat", tld = "tilde" }
-- \widehat von Hand getippt darf nicht zu \hat{\wide} werden
local not_wide = require("luasnip.extras.conditions").make_condition(function(_, _, captures)
    return captures[1] ~= "\\wide"
end)

-- Typed without backslash, e.g. sin -> \sin
local commands = {
    "sin", "cos", "tan", "cot", "csc", "ln", "log", "exp", "star", "perp",
    "arcsin", "arccos", "arctan", "arccot", "arccsc", "arcsec",
    "pi", "zeta", "int", "det", "ker", "dim", "max", "min", "sup", "inf", "gcd",
}

-- @a -> \alpha
local greek = {
    a = "alpha", b = "beta", g = "gamma", G = "Gamma", d = "delta", D = "Delta",
    e = "epsilon", z = "zeta", h = "eta", t = "theta", T = "Theta", i = "iota",
    k = "kappa", l = "lambda", L = "Lambda", m = "mu", n = "nu", x = "xi",
    r = "rho", s = "sigma", S = "Sigma", u = "upsilon", p = "phi", P = "Phi",
    c = "chi", y = "psi", Y = "Psi", w = "omega", W = "Omega",
}

local snippets = {
    -- Brüche
    mi({ trig = "//" }, fmta("\\frac{<>}{<>}", { i(1), i(2) })),
    mi({ trig = "/", trigEngine = tex.numerator_engine, desc = "x/ -> \\frac{x}{}" },
        fmta("\\frac{<>}{<>}", { capture(1), i(1) })),

    -- Indizes und Exponenten
    m({ trig = "(%a)(%d)", trigEngine = "pattern", desc = "x1 -> x_1" },
        fmta("<>_<>", { capture(1), capture(2) })),
    m({ trig = "(%a)_(%d%d)", trigEngine = "pattern", desc = "x_12 -> x_{12}" },
        fmta("<>_{<>}", { capture(1), capture(2) })),
    mi({ trig = "td" }, fmta("^{<>}", { i(1) })),
    mi({ trig = "rd" }, fmta("^{<>}", { i(1) })),
    mi({ trig = "__" }, fmta("_{<>}", { i(1) })),
    mi({ trig = "sts", condition = tex.in_math * require("luasnip.extras.conditions.expand").trigger_not_preceded_by("[i\\]") },
        fmta("_\\text{<>}", { i(1) })),

    -- Vektoren und Matrizen (\cvec und \mat aus uni.cls)
    m({ trig = "cv", desc = "Spaltenvektor: \\cvec{1, 2, 3}" }, fmta("\\cvec{<>}", { i(1) })),
    m({ trig = "mt", desc = "Matrix: \\mat{1, 2; 3, 4}" }, fmta("\\mat{<>}", { i(1) })),
    m({ trig = "pmat" }, fmta("\\begin{pmatrix} <> \\end{pmatrix}", { i(1) })),
    m({ trig = "bmat" }, fmta("\\begin{bmatrix} <> \\end{bmatrix}", { i(1) })),
    mi({ trig = ",." }, fmta("\\vec{<>}", { i(1) })),
    mi({ trig = ".," }, fmta("\\vec{<>}", { i(1) })),
    m({ trig = "(%a),%.", trigEngine = "pattern", priority = 1100 }, fmta("\\vec{<>}", { capture(1) })),
    m({ trig = "(%a)%.,", trigEngine = "pattern", priority = 1100 }, fmta("\\vec{<>}", { capture(1) })),
    m({ trig = "conj" }, fmta("\\overline{<>}", { i(1) })),

    -- Klammern
    mi({ trig = "()" }, fmta("\\left( <> \\right)", { d(1, tex.visual) })),
    mt({ trig = "lr", wordTrig = false }, fmta("\\left( <> \\right)", { d(1, tex.visual) })),
    mt({ trig = "lr(", wordTrig = false }, fmta("\\left( <> \\right)", { d(1, tex.visual) })),
    mt({ trig = "lr|", wordTrig = false }, fmta("\\left| <> \\right|", { d(1, tex.visual) })),
    mt({ trig = "lr{", wordTrig = false }, fmta("\\left\\{ <> \\right\\}", { d(1, tex.visual) })),
    mt({ trig = "lrb", wordTrig = false }, fmta("\\left\\{ <> \\right\\}", { d(1, tex.visual) })),
    mt({ trig = "lr[", wordTrig = false }, fmta("\\left[ <> \\right]", { d(1, tex.visual) })),
    mi({ trig = "lra" }, fmta("\\left\\langle <> \\right\\rangle", { d(1, tex.visual) })),
    m({ trig = "ceil" }, fmta("\\left\\lceil <> \\right\\rceil", { i(1) })),
    m({ trig = "floor" }, fmta("\\left\\lfloor <> \\right\\rfloor", { i(1) })),
    m({ trig = "norm" }, fmta("\\|<>\\|", { i(1) })),
    m({ trig = "set" }, fmta("\\{<>\\}", { i(1) })),

    -- Beschriften (die äußeren {} halten den Abstand zu folgenden + und = richtig)
    mw({ trig = "ub", desc = "\\underbrace{}_{}" }, fmta("{\\underbrace{<>}_{<>}}", { d(1, tex.visual), i(2) })),
    mw({ trig = "ob", desc = "\\overbrace{}^{}" }, fmta("{\\overbrace{<>}^{<>}}", { d(1, tex.visual), i(2) })),
    m({ trig = "ov", desc = "\\overset{}{}, z. B. IV über =" }, fmta("\\overset{<>}{<>}", { i(1), i(2) })),

    -- Größere Konstrukte
    mw({ trig = "box", desc = "Rahmen um eine Formel" }, fmta("\\boxed{<>}", { d(1, tex.visual) })),
    mw({ trig = "sq" }, fmta("\\sqrt{<>}", { d(1, tex.visual) })),
    m({ trig = "tt" }, fmta("\\text{<>}", { i(1) })),
    m({ trig = "mcal" }, fmta("\\mathcal{<>}", { i(1) })),
    m({ trig = "case" }, fmta("\\begin{cases}\n\t<>\n\\end{cases}", { i(1) })),
    mi({ trig = "==" }, fmta("&= <> \\\\", { i(1) })),
    mw({ trig = "dint", priority = 1100 }, fmta("\\int_{<>}^{<>} <>", { i(1, "-\\infty"), i(2, "\\infty"), d(3, tex.visual) })),
    m({ trig = "uuu" }, fmta("\\bigcup_{<>} ", { i(1, "i \\in I") })),
    m({ trig = "nnn" }, fmta("\\bigcap_{<>} ", { i(1, "i \\in I") })),
    mi({ trig = "<->", priority = 1100 }, t("\\leftrightarrow ")),
    -- "<=" wird schon beim Tippen zu \le; folgt noch ">", wird daraus <=>
    mi({ trig = "\\le >", priority = 1100 }, t("\\iff ")),
    mt({ trig = "sum" }, fmta("\\sum_{<>}^{<>} <>", { i(1, "n=1"), i(2, "\\infty"), i(0) })),
    mt({ trig = "prod" }, fmta("\\prod_{<>}^{<>} <>", { i(1, "n=1"), i(2, "\\infty"), d(3, tex.visual) })),
    mt({ trig = "lim" }, fmta("\\lim_{<> \\to <>} ", { i(1, "n"), i(2, "\\infty") })),
    mt({ trig = "limsup" }, fmta("\\limsup_{<> \\to <>} ", { i(1, "n"), i(2, "\\infty") })),
    mt({ trig = "taylor" }, fmta("\\sum_{<>=<>}^{<>} <> (x-a)^<>", { i(1, "k"), i(2, "0"), i(3, "\\infty"), i(4, "c_k"), rep(1) })),
    mt({ trig = "part" }, fmta("\\frac{\\partial <>}{\\partial <>}", { i(1, "V"), i(2, "x") })),
    mt({ trig = "rij" }, fmta("(<>_<>)_{<> \\in <>}", { i(1, "x"), i(2, "n"), rep(2), i(3, "\\N") })),
}

for trig, latex in pairs(symbols) do
    table.insert(snippets, mi({ trig = trig }, t(latex)))
end
for trig, command in pairs(accents) do
    local accent = "\\" .. command .. "{<>}"
    table.insert(snippets, m({ trig = trig }, fmta(accent, { i(1) })))
    table.insert(snippets, m({ trig = "(%a)" .. trig, trigEngine = "pattern", priority = 1100 }, fmta(accent, { capture(1) })))
    table.insert(snippets, m({ trig = "(\\%a+)" .. trig, trigEngine = "pattern", priority = 1100, condition = math_cond * not_wide },
        fmta(accent, { capture(1) })))
end
for trig, latex in pairs(logic) do
    table.insert(snippets, m({ trig = trig }, t(latex)))
end
for _, name in ipairs(commands) do
    table.insert(snippets, m({ trig = name }, t("\\" .. name)))
end
for letter, name in pairs(greek) do
    table.insert(snippets, mi({ trig = "@" .. letter }, t("\\" .. name)))
end

return snippets
