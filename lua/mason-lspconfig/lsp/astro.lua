return {
    before_init = function(_, config)
        local tsdk = config.init_options.typescript.tsdk
        if tsdk and tsdk ~= "" then
            return
        end

        -- Also look for TypeScript bundled with the package via Mason.
        local typescript = require "mason-lspconfig.typescript"
        local install_dir = vim.fn.expand "$MASON/packages/astro-language-server"

        config.init_options.typescript.serverPath = typescript.resolve_tsserver(install_dir, config.root_dir)
        config.init_options.typescript.tsdk = typescript.resolve_tsdk(install_dir, config.root_dir)
    end,
}
