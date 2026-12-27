#!/usr/bin/env bash
set -euo pipefail

# Rebases custom KuroCat branch onto upstream origin/main, rebuilds, and installs
# to ~/.local/opt/kurocat/kurocat (isolated from pacman/AUR and in-app updates).
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
INSTALL_DIR="$HOME/.local/opt/kurocat"
INSTALL_BIN="$INSTALL_DIR/kurocat"
WRAPPER_BIN="$HOME/.local/bin/kurocat"
BRANCH="custom/settings-steppers"

cd "$REPO_DIR"

if [ "${1:-}" != "--no-pull" ]; then
    echo "==> Fetching upstream updates..."
    git fetch upstream main
    git checkout "$BRANCH"
    echo "==> Rebasing $BRANCH onto upstream/main..."
    git rebase upstream/main
fi

echo "==> Building KuroCat..."
bash "$REPO_DIR/linux/build.sh"

echo "==> Installing to $INSTALL_BIN..."
mkdir -p "$INSTALL_DIR" "$HOME/.local/bin" \
    "$HOME/.local/share/applications" "$HOME/.config/autostart"
install -m 755 "$REPO_DIR/linux/kurocat" "$INSTALL_BIN"

cat > "$WRAPPER_BIN" <<EOF
#!/usr/bin/env bash
export KUROCAT_NO_REDIRECT=1
exec "$INSTALL_BIN" "\$@"
EOF
chmod +x "$WRAPPER_BIN"

cat > "$HOME/.local/share/applications/kurocat.desktop" <<EOF
[Desktop Entry]
Name=KuroCat
Name[zh_CN]=KuroCat 黑猫键盘桌宠
Comment=Full-state keyboard & mouse desktop cat pet (custom stepper build)
Comment[zh_CN]=打字/游戏全状态监听键盘小黑猫与暹罗猫桌宠
Name[ru]=KuroCat — питомец-котик
Comment[ru]=Котик на рабочем столе (чёрный и сиамский), который реагирует на клавиатуру и мышь
Exec=env KUROCAT_NO_REDIRECT=1 $INSTALL_BIN
Icon=kurocat
Terminal=false
Type=Application
Categories=Utility;Amusement;
StartupNotify=false
EOF

cat > "$HOME/.config/autostart/kurocat.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=KuroCat
Name[zh_CN]=KuroCat 黑猫桌宠
Name[ru]=KuroCat — питомец-котик
Comment=Native desktop keyboard & mouse cat pet (custom stepper build)
Comment[ru]=Котик на рабочем столе, который реагирует на клавиатуру и мышь
Exec=env KUROCAT_NO_REDIRECT=1 $INSTALL_BIN
Icon=kurocat
Terminal=false
X-GNOME-Autostart-enabled=true
EOF

echo "==> Done! Installed custom KuroCat build to $INSTALL_BIN"
echo "==> Restart KuroCat if it is currently running: pkill -x kurocat; nohup $WRAPPER_BIN >/dev/null 2>&1 &"
