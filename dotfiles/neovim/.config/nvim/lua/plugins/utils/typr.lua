return {
    -- fork with key by key lessons + the unified window (Typing · Lessons · Stats).
    -- Pinned in lazy-lock.json. Once the two PRs (feature/KeyByKeyLessons → main,
    -- feature/UnifiedWindow → main) are merged, switch to main (or back to "nvzone/typr").
    "JF-Morin/typr",
    branch = "feature/UnifiedWindow",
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
