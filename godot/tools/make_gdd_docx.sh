#!/bin/sh
# Regenerates docs/GAME_DESIGN.docx (the Word copy) from docs/GAME_DESIGN.md. Needs pandoc.
cd "$(dirname "$0")/../../docs" && pandoc GAME_DESIGN.md -o GAME_DESIGN.docx --toc --toc-depth=2
