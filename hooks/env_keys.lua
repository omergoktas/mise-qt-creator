-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Puts only launcher/ on PATH so `qtcreator` is callable without exposing Qt
-- Creator's bundled tools (clangd, clang-format, etc.) on PATH.
function PLUGIN:EnvKeys(ctx)
    local file = require("file")
    return {
        { key = "PATH", value = file.join_path(ctx.path, "launcher") },
    }
end
