-- mise-qt-creator, https://github.com/omergoktas/mise-qt-creator
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Ömer Göktaş

-- A mise tool plugin that installs prebuilt Qt Creator releases with
-- aqtinstall, one tool version per Qt Creator release.
PLUGIN = {
    name = "qt-creator",
    version = "1.0.0",
    description = "Install prebuilt Qt Creator releases with aqtinstall",
    homepage = "https://github.com/omergoktas/mise-qt-creator",
    license = "MIT",
    -- PreInstall returns no URL: PostInstall installs with aqtinstall, which
    -- checks every archive against Qt's own SHA-256 checksums, so `mise
    -- install --locked` needs no URL in mise.lock.
    downloads = false,
}
