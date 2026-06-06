#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude"
APP="$CLAUDE_DIR/CrabNotify.app"
PLIST="$HOME/Library/LaunchAgents/com.claude.crabnotify.plist"

echo "📦 インストール開始..."

# ファイルのコピー
mkdir -p "$CLAUDE_DIR"
cp crab_check.py crab_daemon.sh crab_notify.sh crab_widget.swift pikachu.png gyarados.png "$CLAUDE_DIR/"
chmod +x "$CLAUDE_DIR/crab_daemon.sh" "$CLAUDE_DIR/crab_notify.sh"

# .app バンドルの作成
mkdir -p "$APP/Contents/MacOS"
cat > "$APP/Contents/Info.plist" << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>CrabNotify</string>
    <key>CFBundleIdentifier</key>
    <string>com.claude.crabnotify</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

# Swift コンパイル（数十秒かかります）
echo "🔨 コンパイル中..."
swiftc -o "$APP/Contents/MacOS/CrabNotify" "$CLAUDE_DIR/crab_widget.swift"
echo "✅ コンパイル完了"

# LaunchAgent の登録（ログイン時に自動起動）
cat > "$PLIST" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.claude.crabnotify</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>$HOME/.claude/crab_daemon.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
EOF

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"

# Claude Code の hooks 設定
SETTINGS="$CLAUDE_DIR/settings.json"
if [ ! -f "$SETTINGS" ]; then
    cat > "$SETTINGS" << 'EOF'
{
  "hooks": {
    "PreToolUse": [{"hooks": [{"type": "command", "command": "bash ~/.claude/crab_notify.sh notification"}]}],
    "Stop": [{"hooks": [{"type": "command", "command": "bash ~/.claude/crab_notify.sh done"}]}]
  }
}
EOF
    echo "✅ settings.json を作成しました"
else
    echo ""
    echo "⚠️  ~/.claude/settings.json が既存のため、以下の hooks を手動で追加してください："
    echo ""
    echo '  "PreToolUse": [{"hooks": [{"type": "command", "command": "bash ~/.claude/crab_notify.sh notification"}]}],'
    echo '  "Stop": [{"hooks": [{"type": "command", "command": "bash ~/.claude/crab_notify.sh done"}]}]'
    echo ""
fi

echo ""
echo "🎉 完了！Claude Code の作業中にポケモンが通知してくれます"
echo "   承認待ち → ピカチュウ（15秒）"
echo "   タスク完了 → ギャラドス（6秒、クリックで Claude を開く）"
