local astro = require "mason-lspconfig.lsp.astro"

describe("astro before_init", function()
    local temp_dir
    local previous_mason

    local function add_sdk(root)
        local sdk = vim.fs.joinpath(root, "node_modules", "typescript", "lib")
        vim.fn.mkdir(sdk, "p")
        vim.fn.writefile({}, vim.fs.joinpath(sdk, "tsserverlibrary.js"))
        return sdk
    end

    before_each(function()
        temp_dir = vim.fn.tempname()
        vim.fn.mkdir(temp_dir, "p")
        previous_mason = vim.env.MASON
        vim.env.MASON = vim.fs.joinpath(temp_dir, "mason")
    end)

    after_each(function()
        vim.env.MASON = previous_mason
        vim.fn.delete(temp_dir, "rf")
    end)

    it("keeps an explicitly configured tsdk when no automatic SDK is found", function()
        local tsdk = add_sdk(vim.fs.joinpath(temp_dir, "custom"))
        local config = { init_options = { typescript = { tsdk = tsdk } } }

        astro.before_init(nil, config)

        assert.same({ tsdk = tsdk }, config.init_options.typescript)
    end)

    it("keeps an explicitly configured tsdk and server path when a workspace SDK exists", function()
        local tsdk = add_sdk(vim.fs.joinpath(temp_dir, "custom"))
        local workspace = vim.fs.joinpath(temp_dir, "workspace")
        add_sdk(workspace)
        local options = { tsdk = tsdk, serverPath = vim.fs.joinpath(tsdk, "tsserverlibrary.js") }
        local config = { root_dir = workspace, init_options = { typescript = vim.deepcopy(options) } }

        astro.before_init(nil, config)

        assert.same(options, config.init_options.typescript)
    end)

    it("uses the workspace SDK when tsdk is unset", function()
        local workspace = vim.fs.joinpath(temp_dir, "workspace")
        local tsdk = add_sdk(workspace)
        add_sdk(vim.fs.joinpath(vim.env.MASON, "packages", "astro-language-server"))
        local config = { root_dir = workspace, init_options = { typescript = {} } }

        astro.before_init(nil, config)

        assert.same(
            { tsdk = tsdk, serverPath = vim.fs.joinpath(tsdk, "tsserverlibrary.js") },
            config.init_options.typescript
        )
    end)

    it("uses the vendored SDK when the configured tsdk is empty and no workspace SDK exists", function()
        local tsdk = add_sdk(vim.fs.joinpath(vim.env.MASON, "packages", "astro-language-server"))
        local config = { init_options = { typescript = { tsdk = "" } } }

        astro.before_init(nil, config)

        assert.same(
            { tsdk = tsdk, serverPath = vim.fs.joinpath(tsdk, "tsserverlibrary.js") },
            config.init_options.typescript
        )
    end)
end)
