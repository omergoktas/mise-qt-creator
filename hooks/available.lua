-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- Lists the Qt Creator versions that Qt's download servers publish under
-- official_releases/qtcreator, newest first. Older archived versions can still
-- be pinned directly and install through aqtinstall's archive fallback.
function PLUGIN:Available(ctx)
    local aqt = require("aqt")
    local temp = os.getenv("TEMP") or os.getenv("TMPDIR") or "/tmp"
    local out = aqt.run(aqt.program(temp), { "list-qtcreator" })
    local versions = {}
    for version in out:gmatch("%d+%.%d+%.%d+") do
        table.insert(versions, 1, { version = version })
    end
    if #versions == 0 then
        error("Qt's servers list no Qt Creator version", 0)
    end
    return versions
end
