-- Snippets for the text part of a document: math delimiters and environments.
local ls = require("luasnip")
local s, t, i, f, d = ls.snippet, ls.text_node, ls.insert_node, ls.function_node, ls.dynamic_node
local fmta = require("luasnip.extras.fmt").fmta
local rep = require("luasnip.extras").rep
local tex = require("alesius.latex")

local auto = ls.extend_decorator.apply(s, { snippetType = "autosnippet" })

-- Inserts a space after inline math unless the next character is punctuation.
local function space_after_math(args)
    local next_char = args[1][1]:sub(1, 1)
    return (next_char == "" or next_char:match("[%s,.?!:;)%-]")) and "" or " "
end

-- Environment with an optional title: \begin{satz}[Title] only if a title was typed.
local function titled_env(trig, env)
    return s({ trig = trig, condition = tex.line_begin, desc = env }, fmta(
        "\\begin{" .. env .. "}<><><>\n\t<>\n\\end{" .. env .. "}",
        {
            f(function(args) return args[1][1] ~= "" and "[" or "" end, { 1 }),
            i(1),
            f(function(args) return args[1][1] ~= "" and "]" or "" end, { 1 }),
            i(0),
        }
    ))
end

return {
    auto({ trig = "mk", condition = tex.in_text, desc = "Inline-Mathe" },
        fmta("$<>$<><>", { i(1), f(space_after_math, { 2 }), i(2) })),
    auto({ trig = "dm", condition = tex.in_text * tex.word_or_selection, wordTrig = false, desc = "Abgesetzte Mathe" },
        fmta("\\[\n\t<>\n\\]", { d(1, tex.visual) })),
    auto({ trig = "ali", condition = tex.in_text * tex.line_begin, desc = "align*" },
        fmta("\\begin{align*}\n\t<>\n\\end{align*}", { d(1, tex.visual) })),
    auto({ trig = "beg", condition = tex.line_begin, desc = "begin/end" },
        fmta("\\begin{<>}\n\t<>\n\\end{<>}", { i(1), i(0), rep(1) })),
    auto({ trig = "enum", condition = tex.line_begin, desc = "enumerate: 1., 2., …" },
        fmta("\\begin{enumerate}\n\t\\item <>\n\\end{enumerate}", { i(0) })),
    auto({ trig = "abc", condition = tex.line_begin, desc = "enumerate: (a), (b), …" },
        fmta("\\begin{enumerate}[alph]\n\t\\item <>\n\\end{enumerate}", { i(0) })),
    auto({ trig = "item", condition = tex.line_begin, desc = "itemize" },
        fmta("\\begin{itemize}\n\t\\item <>\n\\end{itemize}", { i(0) })),
    s({ trig = "desc", condition = tex.line_begin, desc = "description" },
        fmta("\\begin{description}\n\t\\item[<>] <>\n\\end{description}", { i(1), i(0) })),
    auto({ trig = "...", wordTrig = false, priority = 100, desc = "ldots" }, t("\\ldots")),
    auto({ trig = "bigfun", desc = "Abbildung f: A -> B, x |-> f(x)" },
        fmta("\\begin{align*}\n\t<>: <> &\\longrightarrow <> \\\\\n\t<> &\\longmapsto <>(<>) = <>\n\\end{align*}",
            { i(1), i(2), i(3), i(4), rep(1), rep(4), i(0) })),

    -- Mathematische Umgebungen aus uni.cls
    titled_env("def", "definition"),
    titled_env("satz", "satz"),
    titled_env("lem", "lemma"),
    titled_env("kor", "korollar"),
    titled_env("bem", "bemerkung"),
    titled_env("bsp", "beispiel"),
    titled_env("box", "kasten"),
    titled_env("frage", "frage"),
    titled_env("bew", "proof"),
    s({ trig = "ind", condition = tex.line_begin, desc = "Induktionsbeweis" }, fmta([[
\begin{proof}[Induktion über $<>$]
	\begin{enumerate}
		\item \IA{<> = <>} <>
		\item \IS{<>} Die Behauptung gelte für ein $<> \ge <>$ (Induktionsvoraussetzung). <>
	\end{enumerate}
\end{proof}]], { i(1, "n"), rep(1), i(2, "1"), i(3), rep(1), rep(1), rep(2), i(0) })),
    s({ trig = "auf", condition = tex.line_begin, desc = "Aufgabe" },
        fmta("\\begin{aufgabe}\n\t<>\n\\end{aufgabe}", { i(0) })),
}
