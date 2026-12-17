// Opened by cmd-n (keys.json): a new space on a fresh worktree of the repo the
// focused space is in, like new-space (cmd-shift-n) without the folder picker.
// Outside a git repo it opens a plain space in the same folder. Either way the
// first tab starts the same agent as the focused space, else the agent last
// picked in new-space, else claude.
import { View, div } from "gpui-kit";
import { v_flex } from "gpui-base";
import { agents, closeOverlay, exec, focused, home, notify, panes, props, run, setShared, shared, spaces, theme } from "herdr";

// Shared with new-space, which lists these.
const RECENT = "new-space.recent";
const AGENT = "new-space.agent"; // Set in new-space.
const KEEP = 50; // Kept in step with new-space/main.js.

function remember(folder) {
  const list = shared(RECENT);
  const rest = Array.isArray(list) ? list.filter((f) => f !== folder) : [];
  setShared(RECENT, [folder, ...rest].slice(0, KEEP));
}

// Kept in step with new-space/main.js.
// An admin setting turns Copilot's default model in settings.json into "auto";
// a --model flag on the command line still counts.
const COMMANDS = {
  claude: ["claude"],
  copilot: [`${home()}/dotfiles/bin/copilot`, "--model", "gemini-4-neon"],
  codex: ["codex"],
  antigravity: ["agy"],
};

// Kept in step with new-space/main.js.
async function openSpace(folder, agent) {
  const command = () => COMMANDS[agent] ?? COMMANDS.claude;
  const bin = `${home()}/dotfiles/bin`;
  const r = await exec(`${bin}/worktree-new`, [folder], { timeout: 180_000 });
  if (r.code === 2) {
    remember(folder);
    return run("space.new", { folder, machine: "", argv: [`${bin}/with-direnv`, ...command()] });
  }
  if (r.code !== 0) throw new Error(r.stderr.trim().split("\n").pop() || "worktree-new failed");
  const wt = JSON.parse(r.stdout);
  remember(wt.main);
  const before = new Set(spaces().map((s) => s.id));
  // Named after the repo: left unnamed, Herdr would call it by its branch.
  run("space.new", { folder: wt.folder, name: wt.name, machine: "", argv: [`${bin}/with-direnv`, ...command()] });
  const space = spaces().find((s) => !before.has(s.id))?.id;
  run("tab.new", { space, name: "setup", folder: wt.folder, argv: [`${bin}/worktree-setup`, "--update", "--close", wt.main], focus: false });
}

// The focused terminal's live folder, else the shown space's first terminal's,
// else the folder it was made in.
function currentFolder() {
  const f = focused();
  if (f?.cwd) return f.cwd;
  const space = spaces().find((s) => s.id === f?.space) ?? spaces().find((s) => s.active);
  if (!space) return null;
  const tabs = new Set(space.tabs.map((t) => t.id));
  return panes().find((p) => tabs.has(p.tab) && p.cwd)?.cwd || space.folder || null;
}

// The focused space's agent, preferring the one in the shown tab, as a
// COMMANDS key; null when the space runs none.
function currentAgent() {
  const f = focused();
  const space = f?.space ?? spaces().find((s) => s.active)?.id;
  const list = agents().filter((a) => a.space === space && !a.address?.includes("/"));
  const a = list.find((a) => a.tab === f?.tab) ?? list[0];
  const id = `${a?.app ?? ""} ${a?.program?.key ?? ""} ${a?.program?.name ?? ""}`;
  if (/codex/i.test(id)) return "codex";
  if (/antigravity|\bagy\b/i.test(id)) return "antigravity";
  if (/copilot/i.test(id)) return "copilot";
  if (/claude/i.test(id)) return "claude";
  return null;
}

export default class NewSpaceHere extends View {
  init(_props, cx) {
    const folder = currentFolder();
    const agent = currentAgent() ?? shared(AGENT);
    this.status = folder ? `New worktree of ${folder.replace(home(), "~")}…` : "No folder to copy";
    cx.spawn(async () => {
      if (folder) {
        try {
          await openSpace(folder, agent);
        } catch (e) {
          notify({ title: "Couldn't make a worktree", body: String(e?.message ?? e), level: "error" });
        }
      }
      // Closing the overlay ends this copy and its tasks, so it closes last.
      const overlay = props()?.overlay;
      if (overlay) closeOverlay(overlay);
    });
  }

  render() {
    const t = theme();
    return v_flex().id("root").size_full().p(16).gap(8).text_size(13)
      .child(div().text_color(t.foreground).font_semibold().child("New space"))
      .child(div().text_color(t.dim).child(this.status));
  }
}
