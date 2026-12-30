#!/usr/bin/env bash

# حذف الأداة واختصارها وأيقونتها فقط
rm -f "$HOME/.local/bin/wta"
rm -f "$HOME/.local/share/applications/wta.desktop"
rm -f "$HOME/.local/share/icons/wta/wta.svg"
command -v update-desktop-database >/dev/null && update-desktop-database "$HOME/.local/share/applications"

echo "Tool removed"
echo "Apps you created earlier were not removed. Delete them with wta -r name before removing the tool"
