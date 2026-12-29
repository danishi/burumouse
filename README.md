<img src="docs/app-icon.png" width="128" alt="BuruMouse icon">

# BuruMouse

A tiny mouse jiggler that lives in the macOS menu bar. When it nudges your cursor, the arrow icon shivers (*buru buru* in Japanese).

[日本語](#日本語)

| Off | On | Moving the cursor | Permission needed |
| :---: | :---: | :---: | :---: |
| <img src="docs/icon-off.png" width="66" alt="Off"> | <img src="docs/icon-on.png" width="66" alt="On"> | <img src="docs/icon-shake.gif" width="66" alt="Moving the cursor"> | <img src="docs/icon-permission.png" width="66" alt="Permission needed"> |

- **Left click** the icon to turn it on or off. **Right click** (or Control-click) for the menu.
- Moves the cursor 4 pt and back, only after you have been idle for 30 seconds to 5 minutes. It stays out of your way while you work.
- Keeps the display awake while it is on, and pauses while the screen is locked.
- Can turn itself off after 1, 2, 4 or 8 hours.
- Launches at login and remembers whether it was on.
- Native Swift with no dependencies, no polling and no network access.

## Install

Requires macOS 13 or later and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/danishi/burumouse.git
cd burumouse
./scripts/install.sh
```

The first time you turn it on, macOS asks for **Accessibility** permission, which is needed to move the cursor. Allow BuruMouse in System Settings > Privacy & Security > Accessibility.

The app is signed ad hoc, so macOS treats each rebuild as a different app. If it stops moving the cursor after an update, remove BuruMouse from the Accessibility list and allow it again.

## Privacy

BuruMouse uses the Accessibility permission only to move the cursor. It reads how long you have been idle, never what you type or click, and it makes no network connections.

## Uninstall

Turn off **Launch at Login** in the menu, quit BuruMouse, and move `/Applications/BuruMouse.app` to the Trash.

## 日本語

macOSのメニューバーに常駐する、軽量なマウスジグラーです。カーソルを動かすと、矢印のアイコンがぶるぶる震えます。

| オフ | オン | カーソルを動かした瞬間 | 許可が必要 |
| :---: | :---: | :---: | :---: |
| <img src="docs/icon-off.png" width="66" alt="オフ"> | <img src="docs/icon-on.png" width="66" alt="オン"> | <img src="docs/icon-shake.gif" width="66" alt="カーソルを動かした瞬間"> | <img src="docs/icon-permission.png" width="66" alt="許可が必要"> |

- アイコンの**左クリック**でオンオフ、**右クリック**(またはControl+クリック)でメニューを開きます。
- 30秒〜5分操作がないときだけ、カーソルを4pt動かして元の位置に戻します。作業の邪魔はしません。
- オンの間は画面がスリープしません。画面ロック中は休止します。
- 1・2・4・8時間後に自動でオフにできます。
- ログイン時に自動で起動し、前回のオンオフを引き継ぎます。
- Swift製で、外部ライブラリ、ポーリング、通信は使っていません。

### インストール

macOS 13以降と、Xcode Command Line Tools(`xcode-select --install`)が必要です。

```bash
git clone https://github.com/danishi/burumouse.git
cd burumouse
./scripts/install.sh
```

初めてオンにすると、カーソルを動かすための**アクセシビリティ**の許可を求められます。「システム設定 > プライバシーとセキュリティ > アクセシビリティ」でBuruMouseを許可してください。

署名はアドホック署名のため、ビルドし直すとmacOSからは別のアプリに見えます。更新後にカーソルが動かなくなったら、アクセシビリティの一覧からBuruMouseを削除し、もう一度許可してください。

### プライバシー

アクセシビリティの許可は、カーソルを動かすためだけに使います。読み取るのは操作していない時間の長さだけで、入力やクリックの内容は見ません。通信もしません。

### アンインストール

メニューの「ログイン時に起動」をオフにして終了し、`/Applications/BuruMouse.app`をゴミ箱に入れます。

## License

[MIT](LICENSE)
