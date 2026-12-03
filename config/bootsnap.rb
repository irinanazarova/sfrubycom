# Bootsnap loads this file automatically (see Bootsnap.default_setup).
#
# Enable frozen string literals across the app, but not dependencies.
# This configuration should be kept in sync with
# `AllCops/StringLiteralsFrozenByDefault` in `.rubocop.yml`
Bootsnap.enable_frozen_string_literal(app_only: true)
