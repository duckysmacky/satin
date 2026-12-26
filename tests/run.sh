#!/usr/bin/env bash
# Unit tests. /usr/bin/qmltestrunner may be the one of Qt 5, which exits without a word.
cd "$(dirname "$0")/.." || exit 1
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests | grep -v '^PASS'
exit "${PIPESTATUS[0]}"
