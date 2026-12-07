# LAB1095 Agents: setup guide for an AI agent

Goal: get the person logged in to **LAB1095 Agents** (self-hosted Rakazo, https://agents.lab1095.dev) with the LAB1095 Workspace plugin connected. Do as much as you can on their computer; stop and hand off only where this file says only the person can act.

**Talk to the person in Brazilian Portuguese**, short and plain. Before each command that changes their computer, say in one sentence what it does. Never ask for or print passwords, tokens or codes in chat. Ask before anything that needs `sudo`; if sudo is not available to you (no terminal), the script prints the one `apt` line: hand that command to the person to paste in their own Terminal, and keep going. Never send a message, e-mail or WhatsApp on their behalf without their OK.

## Facts
- Server: `https://agents.lab1095.dev`. Login is Google, with their `@lab1095.com.br` account only. The account is created on first login.
- The app UI may be in English or Portuguese, depending on the computer's language. Names below are English, with the pt-BR label in parentheses. Match either.
- Official downloads (latest): `https://rakazo.com/api/download?platform=mac|windows|linux`. Phones: App Store `https://apps.apple.com/app/rakazo/id6801531099`, Google Play `https://play.google.com/store/apps/details?id=com.rakazo.app`.
- The desktop app first opens **Rakazo Cloud** (app.rakazo.com), which is NOT ours. The installers below write `setup.json` so it opens our server directly.

## 1. Install the desktop app and pre-set the server
Detect the OS (`uname -s`, or `$env:OS` on Windows). Run the matching script. It is idempotent, installs the app, and writes `setup.json` before the first launch:
- Linux: `curl -fsSL https://agents.lab1095.dev/guide/install-linux.sh | bash` (Debian/Ubuntu: asks for sudo once to install libfuse2; other distros: it tells you which package to install).
- macOS: `curl -fsSL https://agents.lab1095.dev/guide/install-mac.sh | bash`
- Windows (PowerShell): `irm https://agents.lab1095.dev/guide/install-windows.ps1 | iex`

The download is large (about 160 MB on Linux, 260 MB on Mac, 150 MB on Windows) and takes several minutes: run it with a long timeout or in the background, and if it is cut off, just run it again (it is idempotent).

You may read a script first (same URL, `curl -fsSL`). If you can't run them, do the same by hand: download the app, then create `setup.json` with exactly
`{"mode":"existing","serverUrl":"https://agents.lab1095.dev"}` at `~/.config/Rakazo/` (Linux), `~/Library/Application Support/Rakazo/` (macOS) or `%APPDATA%\Rakazo\` (Windows), UTF-8 without BOM.

Rules for `setup.json`: only write it while the app is **not running**; if a different one already exists, do not overwrite it without asking (the scripts skip it; `RAKAZO_OVERWRITE=1` replaces it and keeps a `.bak`). If the app is already open on the wrong server, the person can use the menu **Change Rakazo Server…** (or the tiny gray **Change server** (Trocar servidor) link at the bottom of the first screen, shortcut Ctrl/⌘+Shift+K) → **Existing instance** (Instância existente) → paste the address → **Continue** (Continuar).

Check: the app starts on a **Create your account** (Crie sua conta) or **Welcome back** (Que bom ter você de volta) screen with only **Continue with Google**. If it also offers Apple or email, it is Rakazo Cloud and the server is wrong: fix it as above.
Open the app for them (Linux: menu item "Rakazo" or `~/Applications/Rakazo.AppImage`; Mac: `open -a Rakazo`; Windows: Start menu). Don't ask them to hunt for it.

**Phones** (not scriptable): tell them 3 taps. Install the app (links above) → on the sign-in screen tap **Use a custom server** (Usar um servidor personalizado, footer) → paste `https://agents.lab1095.dev`, tap **Save** (Salvar) → sign in with Google.

## 2. Sign in (only the person can do this)
Say: "Entre com o Google usando o seu e-mail @lab1095.com.br na janela do Rakazo." Wait until they confirm. Check: they see the chat/home of LAB1095 Agents, not an error.

## 3. Add the plugin (guide step 2)
In the app: bottom of the left sidebar, button **Connect apps** (Conectar aplicativos; plug icon; shortcut Ctrl+Shift+A, ⌘+Shift+A on Mac). Search `LAB1095`, click **Add** (Adicionar) on **LAB1095 Workspace**. On the page that opens: click the black **Connect** (Conectar) button, then under **Skills** (Habilidades) click **Add skills** (Adicionar habilidades; it turns into **Remove skills**, Remover habilidades).
- Leave **Install for organization** (Instalar para a organização) UNCHECKED, always. If you see that checkbox in either language, make sure it is off.
- Already shows **Added**, or **Remove skills**? New accounts come with it: skip to step 4.
Check: **Remove skills** is visible. If you can drive their desktop app or browser (`https://agents.lab1095.dev/app?integrations`), do these clicks yourself; otherwise guide them one click at a time.

## 4. Log in to the four apps (only the person can do this)
In the plugin page, click **Sign in** (Entrar) on each row, one at a time; a login window opens.
- `gmail`, `google-calendar`, `google-drive`: pick the `@lab1095.com.br` account → **Continue** → **Allow** (Permitir) at the end of the page.
- `slack`: confirm the workspace is **LAB1095** → **Allow** (Permitir).
Check: each row shows a green ✓ instead of **Sign in**. **Reconnect** (Reconectar) means the login expired: click it. Wrong Slack workspace: **Reconnect** and choose LAB1095.

## 5. WhatsApp (optional for the person; ask first, only in their **Personal** space, never a team space)
1. Their phone: WhatsApp → **Settings** (iPhone) or **⋮** (Android) → **Linked devices** → **Link a device**; leave the QR scanner open.
2. In the chat with their bot, send: `Abra o WhatsApp Web (web.whatsapp.com) no seu computador e me mande um print da tela do QR code agora. Depois não clique em mais nada.`
3. They scan the screenshot right away (the QR changes every ~20 s; if it expired, ask the bot for a new one). Phone-only: ask the bot for the 8-character code (**Link with phone number**).
Tell them: open WhatsApp on the phone at least every 14 days; never use it for bulk messages.

## 6. First run
In the bot chat, they send the message from the "Comece a usar" step at https://agents.lab1095.dev/guide/#teste (copy it from there verbatim; it makes the bot scan e-mail, calendar, Slack, WhatsApp and create two weekday routines at 8:15 and 17:45, sending nothing without their OK). If an approval card appears, they click **Approve** (Aprovar).
Check: the bot answers with real data and confirms the two routines.

## Troubleshooting
- Bot can't use Gmail/Calendar/Drive/Slack: `https://agents.lab1095.dev/app?mcp` → the four apps must be **All bots**, not **No bots**.
- Bot ignores LAB1095 rules: plugin page → **Add skills**.
- Google error: only `@lab1095.com.br` works.
- Account created on Rakazo Cloud by mistake: ignore it; use `agents.lab1095.dev`.
- Linux app won't start: the installer's libfuse2 step failed; rerun it.
- Full human guide (with screenshots): https://agents.lab1095.dev/guide/

When done, tell the person in one short message what is ready and what (if anything) is left for them.
