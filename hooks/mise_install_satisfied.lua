-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Reports whether the install holds Qt Creator's program and the launcher on
-- PATH, with no network. When it does not, mise runs PostInstall again on the
-- same install, which adds what is missing.
function PLUGIN:MiseInstallSatisfied(ctx)
    local creator = require("creator")
    local file = require("file")
    if not file.exists(creator.binary(file, ctx.path)) then
        return { satisfied = false, reason = "Qt Creator's program is missing" }
    end
    if not file.exists(creator.launcher(file, ctx.path)) then
        return { satisfied = false, reason = "the qtcreator launcher is missing" }
    end
    return { satisfied = true }
end
