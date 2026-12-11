-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Installs Qt Creator with aqtinstall directly into the version's install
-- directory and writes a standalone launcher under launcher/ so only
-- `qtcreator` enters PATH, keeping Qt Creator's bundled tools off PATH.

local function binary_path(file, root)
    if RUNTIME.osType == "darwin" then
        return file.join_path(root, "Qt Creator.app", "Contents", "MacOS", "Qt Creator")
    elseif RUNTIME.osType == "windows" then
        return file.join_path(root, "bin", "qtcreator.exe")
    end
    return file.join_path(root, "bin", "qtcreator")
end

local function write_launcher(cmd, file, root)
    local launcher_dir = file.join_path(root, "launcher")
    file.mkdir(launcher_dir)
    local name = RUNTIME.osType == "windows" and "qtcreator.cmd" or "qtcreator"
    local path = file.join_path(launcher_dir, name)
    local content
    if RUNTIME.osType == "windows" then
        content = '@"%~dp0..\\bin\\qtcreator.exe" %*\r\n'
    elseif RUNTIME.osType == "darwin" then
        content = '#!/bin/sh\nexec "$(dirname "$0")/../Qt Creator.app/Contents/MacOS/Qt Creator" "$@"\n'
    else
        content = '#!/bin/sh\nexec "$(dirname "$0")/../bin/qtcreator" "$@"\n'
    end
    local handle, err = io.open(path, "wb")
    if not handle then
        error("cannot write Qt Creator launcher: " .. tostring(err), 0)
    end
    handle:write(content)
    handle:close()
    if RUNTIME.osType ~= "windows" then
        cmd.exec(path, { shell = { "chmod", "755" } })
    end
end

function PLUGIN:PostInstall(ctx)
    local aqt = require("aqt")
    local cmd = require("cmd")
    local file = require("file")
    local log = require("log")
    local root, version = ctx.rootPath, ctx.runtimeVersion
    local arguments = { "install-qtcreator", aqt.host(), version, "--outputdir", root }
    if RUNTIME.cacheDirPath then
        table.insert(arguments, "--keep")
        table.insert(arguments, "--archive-dest")
        table.insert(arguments, file.join_path(RUNTIME.cacheDirPath, "archives", version))
    end
    log.info("installing Qt Creator " .. version)
    aqt.run(aqt.program(root), arguments)
    local binary = binary_path(file, root)
    if not file.exists(binary) then
        error("aqt finished, but Qt Creator binary is missing at " .. binary, 0)
    end
    write_launcher(cmd, file, root)
end
