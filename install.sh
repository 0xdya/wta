#!/usr/bin/env bash

# رابط المستودع للتثبيت المباشر بأمر واحد
repo="${WTA_REPO:-https://raw.githubusercontent.com/0xdya/wta/main}"

# مكان المشروع (في حال التثبيت المحلي)
dir=$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)

# اكتشاف مدير الحزم
detect_pkg_cmd() {
    if command -v pacman >/dev/null 2>&1; then
        echo "sudo pacman -S"
    elif command -v dnf >/dev/null 2>&1; then
        echo "sudo dnf install"
    elif command -v apt >/dev/null 2>&1; then
        echo "sudo apt install"
    elif command -v zypper >/dev/null 2>&1; then
        echo "sudo zypper install"
    else
        echo ""
    fi
}

# التحقق من وجود أي متصفح مدعوم
has_browser() {
    local b
    if [ -n "$WTA_BROWSER" ] && command -v "$WTA_BROWSER" >/dev/null 2>&1; then
        return 0
    fi
    for b in chromium chromium-browser google-chrome-stable google-chrome \
             brave brave-browser vivaldi microsoft-edge-stable helium-browser \
             zen-browser firefox librewolf floorp waterfox; do
        command -v "$b" >/dev/null 2>&1 && return 0
    done
    [ -x /opt/zen-browser-bin/zen-bin ] && return 0
    return 1
}

# فحص المتطلبات
missing=""
optional_missing=""
command -v curl >/dev/null 2>&1 || missing="$missing curl"
if ! command -v magick >/dev/null 2>&1 && ! command -v convert >/dev/null 2>&1; then
    missing="$missing imagemagick"
fi
has_browser || missing="$missing ${WTA_BROWSER:-chromium}"
command -v fzf >/dev/null 2>&1 || optional_missing="$optional_missing fzf"

pkg_cmd=$(detect_pkg_cmd)
if [ -n "$missing" ]; then
    echo "Missing required:$missing"
    [ -n "$pkg_cmd" ] && echo "Install with: $pkg_cmd$missing"
fi
if [ -n "$optional_missing" ]; then
    echo "Optional (for interactive TUI):$optional_missing"
    [ -n "$pkg_cmd" ] && echo "Install with: $pkg_cmd$optional_missing"
fi

# تثبيت السكربت (محليًا أو عبر التحميل المباشر)
mkdir -p "$HOME/.local/bin"
if [ -n "$dir" ] && [ -f "$dir/src/wta" ]; then
    cp "$dir/src/wta" "$HOME/.local/bin/wta"
else
    if ! command -v curl >/dev/null 2>&1; then
        echo "Error: curl is required for online install"
        exit 1
    fi
    tmp=$(mktemp)
    trap 'rm -f "$tmp"' EXIT
    if ! curl -fsSL --max-time 30 "$repo/src/wta" -o "$tmp"; then
        echo "Error: failed to download wta"
        exit 1
    fi
    if ! bash -n "$tmp"; then
        echo "Error: downloaded script is invalid"
        exit 1
    fi
    mv -f "$tmp" "$HOME/.local/bin/wta"
    trap - EXIT
fi
chmod +x "$HOME/.local/bin/wta"

# تثبيت أيقونة تطبيق WTA
mkdir -p "$HOME/.local/share/icons/wta"
if [ -n "$dir" ] && [ -f "$dir/img/wta.svg" ]; then
    cp -f "$dir/img/wta.svg" "$HOME/.local/share/icons/wta/wta.svg"
elif command -v curl >/dev/null 2>&1; then
    curl -fsSL --max-time 15 "$repo/img/wta.svg" -o "$HOME/.local/share/icons/wta/wta.svg" 2>/dev/null || true
fi

# إضافة المجلد إلى PATH إن لم يكن فيه
reload=0
case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *)
        line='export PATH="$HOME/.local/bin:$PATH"'
        rc=""
        case "$SHELL" in
            */fish) fish -c 'fish_add_path ~/.local/bin' ;;
            */zsh) rc="$HOME/.zshrc" ;;
            *) rc="$HOME/.bashrc" ;;
        esac
        # لا نكرر السطر إن كان موجودًا
        if [ -n "$rc" ]; then
            grep -qxF "$line" "$rc" 2>/dev/null || echo "$line" >> "$rc"
        fi
        export PATH="$HOME/.local/bin:$PATH"
        reload=1
        ;;
esac

echo "Installed successfully"
echo "Usage: wta            (interactive TUI)"
echo "       wta -d         (add/remove WTA app in launcher)"
echo "       wta name url [icon]"

# فتح صدفة جديدة ليعمل الأمر في نفس النافذة
if [ "$reload" -eq 1 ] && [ -t 0 ]; then
    echo "Added ~/.local/bin to PATH, opening a new shell here"
    exec "$SHELL"
fi
