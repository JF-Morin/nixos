return {
    -- fork with key by key lessons + the unified window (Typing · Lessons · Stats).
    -- Pinned in lazy-lock.json.
    "JF-Morin/typr",
    branch = "main",
    dependencies = "nvzone/volt",
    cmd = { "Typr", "TyprStats", "TyprLessons" },
    keys = {
        { "<leader>tt", "<cmd>Typr<cr>", desc = "Typr" },
    },
    opts = {
        on_attach = function()
            -- mini.pairs would insert closing brackets/quotes while typing
            vim.b.minipairs_disable = true
        end,
    },
}
