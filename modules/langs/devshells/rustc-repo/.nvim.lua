local rust_root = vim.fs.root(0, { ".git" }) or vim.fn.getcwd()

vim.g.rustaceanvim = vim.tbl_deep_extend("force", vim.g.rustaceanvim, {
    server = {
        default_settings = {
            ["rust-analyzer"] = {
                rustc = {
                    source = rust_root .. "/Cargo.toml",
                },

                checkOnSave = false,

                check = {
                    invocationStrategy = "once",
                    overrideCommand = {
                        "python3",
                        "x.py",
                        "check",
                        "--json-output",
                        "--build-dir",
                        "build-rust-analyzer",
                    },
                },

                procMacro = {
                    enable = true,
                    server = rust_root .. "/build/host/stage0/libexec/rust-analyzer-proc-macro-srv",
                },

                cargo = {
                    target = os.getenv("RA_TARGET"),
                    sysrootSrc = rust_root .. "/library",

                    extraEnv = {
                        RUSTC_BOOTSTRAP = "1",
                    },

                    buildScripts = {
                        enable = true,
                        invocationStrategy = "once",
                        overrideCommand = {
                            "python3",
                            "x.py",
                            "check",
                            "--json-output",
                            "--compile-time-deps",
                            "--build-dir",
                            "build-rust-analyzer",
                        },
                    },
                },

                server = {
                    extraEnv = {
                        RUSTUP_TOOLCHAIN = "nightly",
                    },
                },
            },
        },
    },
})
