return {
    "stevearc/aerial.nvim",
    config = function()
        require("aerial").setup({
            backends = {"treesitter", "lsp", "markdown", "asciidoc", "man"},
            filter_kind = {"Array", "Boolean", "Class", "Constant", "Constructor", "Enum", "EnumMember", "Event",
                           "Field", "File", "Function", "Interface", "Key", "Method", "Module", "Namespace", "Null",
                           "Number", "Object", "Operator", "Package", "Property", "String", "Struct", "TypeParameter",
                           "Variable"},
            show_guides = true,
            guides = {
                mid_item = "├─",
                last_item = "╰─",
                nested_top = "│ ",
                whitespace = "  "
            },
            manage_folds = true,
            link_folds_to_tree = true,
            link_tree_to_folds = true

        })
        keys = {{vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle<cr>", {
            desc = "Open Aerial"
        })}}
    end

}
