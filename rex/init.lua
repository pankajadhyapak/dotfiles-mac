™-- Rex config. After a change: rex config check && rex config reload.

-- Shared helpers, global so the files required below can use them.
lib = {}
lib.HOME = os.getenv("HOME")
lib.CLAUDE = { "claude", "--dangerously-skip-permissions" }
lib.SHELL = "com.superlogical.terminal.shell"

function lib.trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

-- The folder of the focused terminal's program, or nil.
-- shortcut: local folders only (rex.exec.session, for remote hosts, is not in Rex 1.0.1).
function lib.focused_dir(ctx)
  if not ctx.block_id then return nil end
  local p = rex.call("block.method", { session_id = ctx.session_id, block_id = ctx.block_id, method = "process" })
  return p and p.foreground and p.foreground.cwd
end

-- A terminal that runs `command` through an interactive zsh, so zshrc loads
-- local.zsh and secrets.zsh first (Jira tokens for the Atlassian MCP).
function lib.terminal(cwd, command)
  if command then command = lib.with({ "zsh", "-ic", 'exec "$@"', "zsh" }, unpack(command)) end
  return rex.layout.block{ flavor = lib.SHELL, options = { cwd = cwd, command = command } }
end

function lib.with(list, ...)
  local out = { unpack(list) }
  for _, v in ipairs({ ... }) do out[#out + 1] = v end
  return out
end

-- A tab in the session labeled `label`, made when missing. Shows that session.
-- REX_SESSION_NAMING=false stops Claude's Rex hook from renaming the session, so the next call finds it again.
function lib.tab_in_session(label, window_label, layout)
  layout.block.options.env = { REX_SESSION_NAMING = "false" }
  local list, err = rex.call("session.list")
  if not list then error(err, 0) end
  local sid
  for _, s in ipairs(list.sessions or {}) do
    if s.label == label then sid = s.session_id end
  end
  if sid then
    local _, e = rex.session.new_window{ session_id = sid, window_label = window_label, layout = layout }
    if e then error(e, 0) end
  else
    local s, e = rex.call("session.create", { label = label, initial_windows = { { window_label = window_label, layout = layout } } })
    if not s then error(e, 0) end
    sid = s.session_id
  end
  rex.client.queue("session.select", { session_id = sid })
end

-- A tab with Claude, in the focused terminal's folder.
rex.action{
  name     = "claude_tab",
  title    = "Claude: New Tab",
  category = "Claude",
  run = function(ctx, args)
    local w, err = rex.session.new_window{ layout = lib.terminal(lib.focused_dir(ctx), lib.CLAUDE) }
    if err then error(err, 0) end
    -- new_window makes the tab active in the session, but the app does not show it without this.
    rex.client.queue("session.select", { session_id = ctx.session_id, window_id = w.window_id })
  end,
}

-- shift+cmd+c replaces Rex's Enter Copy Mode (still in the command palette).
rex.bind("shift+cmd+c", "claude_tab")

-- Go to tab: alt+1..8, alt+9 = last tab. The app's cmd+number menu shortcuts stay (rex.unbind can't reach them).
for i = 1, 9 do
  rex.bind("alt+" .. i, "client.tab.goto", { index = i == 9 and -1 or i })
end

-- work.lua (work actions) is local and not committed: load it only when present.
local ok, err = pcall(require, "work")
if not ok and not tostring(err):find("module '?work'? not found") then error(err, 0) end
