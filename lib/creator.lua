-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Where an install's Qt Creator program and its launcher lie, which the hooks share.

local M = {}

function M.binary(file, root)
    if RUNTIME.osType == "darwin" then
        return file.join_path(root, "Qt Creator.app", "Contents", "MacOS", "Qt Creator")
    elseif RUNTIME.osType == "windows" then
        return file.join_path(root, "bin", "qtcreator.exe")
    end
    return file.join_path(root, "bin", "qtcreator")
end

function M.launcher(file, root)
    return file.join_path(root, "launcher", RUNTIME.osType == "windows" and "qtcreator.cmd" or "qtcreator")
end

return M
