-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- aqtinstall, the program that does the installing: the release of
-- omergoktas/aqtinstall this plugin was written for, a standalone program
-- for each system that needs no Python. The plugin downloads and verifies it
-- itself, by the version and checksums below.

local checksum = require("checksum")
local cmd = require("cmd")
local file = require("file")
local http = require("http")
local log = require("log")

local M = {}

M.version = "5.0.0"

-- Each release file by mise's system and architecture names, with its
-- SHA-256, which GitHub reports for the release's assets.
local releases = {
    ["linux-amd64"] = {
        name = "aqt-linux-amd64",
        sha256 = "662a20280ad7c7b928d6f84dea4b40e0a533c7da37f80f591ecd9d8b494fa2be",
    },
    ["linux-arm64"] = {
        name = "aqt-linux-arm64",
        sha256 = "2cacbd20d32fad5efc82ae5b51bdf000c3998fb213af4aa42e73d1ed0fe4e539",
    },
    ["darwin-amd64"] = {
        name = "aqt-macos-amd64",
        sha256 = "0539f79bffc3255430bb7ad7477b92f7f28cbc61d4f03daf80c27883344a85d7",
    },
    ["darwin-arm64"] = {
        name = "aqt-macos-arm64",
        sha256 = "bb22d62a786da2052bc7a5f829db5a39e8c01ebd3553e8e9c45cba837c2f4a33",
    },
    ["windows-amd64"] = {
        name = "aqt-windows-amd64.exe",
        sha256 = "a17260320f04da4beb0ee1b94f4ce2e445da78ca963b00e140c72ac8f3a0d6d9",
    },
    ["windows-arm64"] = {
        name = "aqt-windows-arm64.exe",
        sha256 = "fa1243869a23678c6c5833665949e85c346e2c97c4095ad876d9a956b6994c66",
    },
}

-- Runs a program with the arguments given, each passed exactly as it is, and
-- returns what it printed. Raises with the program's own messages when it
-- fails. Needs at least one argument.
local function exec(program, arguments)
    local shell = { program }
    for index = 1, #arguments - 1 do
        table.insert(shell, arguments[index])
    end
    return cmd.exec(arguments[#arguments], { shell = shell })
end

-- The host name aqtinstall expects: mac, linux, linux_arm64, windows or
-- windows_arm64.
function M.host()
    local own = ({ darwin = "mac", linux = "linux", windows = "windows" })[RUNTIME.osType]
    if not own then
        error("unsupported host OS: " .. tostring(RUNTIME.osType), 0)
    end
    if own ~= "mac" and RUNTIME.archType == "arm64" then
        own = own .. "_arm64"
    end
    return own
end

-- Returns the path of the aqt program, downloading and checking it first
-- when it is missing or damaged.
function M.program(fallback_folder)
    local release = releases[RUNTIME.osType .. "-" .. RUNTIME.archType]
    if not release then
        error("aqtinstall has no build for " .. RUNTIME.osType .. " on " .. RUNTIME.archType, 0)
    end
    local folder = file.join_path(RUNTIME.cacheDirPath or fallback_folder, "aqt", M.version)
    file.mkdir(folder)
    local program = file.join_path(folder, RUNTIME.osType == "windows" and "aqt.exe" or "aqt")
    if file.exists(program) and pcall(checksum.verify, program, "sha256:" .. release.sha256) then
        return program
    end
    local url = "https://github.com/omergoktas/aqtinstall/releases/download/v" .. M.version .. "/" .. release.name
    local partial = program .. "." .. tostring(os.time()) .. tostring(math.random(100000, 999999))
    log.info("downloading aqtinstall " .. M.version)
    http.download_file({ url = url }, partial)
    checksum.verify(partial, "sha256:" .. release.sha256)
    if RUNTIME.osType ~= "windows" then
        exec("chmod", { "755", partial })
    end
    if file.exists(program) then
        file.remove(program)
    end
    file.move(partial, program)
    return program
end

function M.run(program, arguments)
    return exec(program, arguments)
end

return M
