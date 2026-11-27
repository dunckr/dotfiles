import { View, div, image, svg } from "gpui-kit";
import { h_flex, v_flex } from "gpui-base";
import { theme, run, props, window, shared, setShared, updates, layout, spaces, panes, machines, exec, home, notify, checking } from "herdr";

// Herdr has no "space closed" event, so the top bar (always mounted) watches
// spaces() and hands each local space that disappears to worktree-remove,
// which deletes it only if worktree-new made it and git sees no changes.
const known = new Map(); // space id -> folders it was in
function watchClosedSpaces() {
  if (checking() || machines().find((m) => m.name === null)?.layout !== "ready") return;
  const now = spaces().filter((s) => !s.machine);
  const all = panes();
  const where = (s) => {
    const tabs = new Set(s.tabs.map((t) => t.id));
    return [s.folder, ...all.filter((p) => tabs.has(p.tab) && p.cwd).map((p) => p.cwd)].filter(Boolean);
  };
  const open = now.flatMap(where);
  const inside = (p, dir) => p === dir || p.startsWith(dir + "/");
  for (const [id, folders] of known) {
    if (now.some((s) => s.id === id)) continue;
    known.delete(id);
    const folder = folders[0];
    if (!folder || open.some((p) => inside(p, folder))) continue;
    exec(`${home()}/dotfiles/bin/worktree-remove`, [folder], { timeout: 120_000 }).then((r) => {
      if (r.code === 1) notify({ title: "Kept worktree", body: r.stderr.trim().split("\n").pop() || folder, level: "warning" });
    }, () => {});
  }
  for (const s of now) known.set(s.id, where(s));
}

function find(node, id) {
  if (node?.id === id) return node;
  for (const child of node?.children ?? []) {
    const found = find(child, id);
    if (found) return found;
  }
  return null;
}

// The sidebar's rail goes by its width, not a flag: dragging its edge narrows it too.
const narrow = () => (find(layout(), "sidebar")?.size?.px ?? Infinity) < 160;

// To the rail (on macOS wide enough for the traffic lights), or back to the width it had.
function toggleSidebar() {
  const width = find(layout(), "sidebar")?.size?.px;
  if (!narrow()) setShared("sidebar.width", width);
  // Mods edited before the rail went by width still read the flag.
  setShared("sidebar.collapsed", !narrow());
  run("layout.resize", { id: "sidebar", px: narrow() ? (shared("sidebar.width") ?? 268) : window()?.platform === "macos" ? 76 : 44 });
}

export default class WorkspaceChrome extends View {
  button(id, label, action) {
    const t = theme();
    return div().id(id).size(26).flex_none().flex().items_center().justify_center().rounded(6).text_color(t.muted).hover(s => s.bg(t.hover).text_color(t.foreground))
      .on_mouse_down("left", (_e, cx) => cx.stop_propagation()).on_click(action).child(label);
  }
  render() {
    const t = theme();
    const collapsed = narrow();
    if (!props()?.footer) watchClosedSpaces();
    if (props()?.footer) {
      const row = (id, icon, label, dim, action) => h_flex().id(id).h(28).px(8).gap(9).items_center().rounded(8)
        .when(collapsed, el => el.relative().w(32).px(0).justify_center().tooltip(label))
        .text_color(dim ? t.dim : t.muted).hover(s => s.bg(t.hover).text_color(t.foreground)).cursor_pointer()
        .on_click(action).child(svg(`mods/chrome/${icon}.svg`).size(14))
        .when(!collapsed, el => el.child(label));
      const ready = div().size(6).rounded_full().bg(t.accent);
      return v_flex().size_full().bg(t.chrome).border_t(1).border_color(t.border).px(8).pt(4).pb(8).text_size(13)
        .when(collapsed, el => el.px(0).items_center())
        .child(row("settings", "settings", "Settings", false, () => run("app.settings"))
          .when(Boolean(updates().app.ready), el => el.child(collapsed ? ready.absolute().top(5).right(6) : ready)))
        .child(row("machine", "plus", "Add machine", true, () => run("mod.open", { name: "machine-add" })));
    }
    return h_flex().size_full().bg(t.chrome).pl(collapsed ? 6 : 14).pr(10).gap(4).items_center().text_size(13.5)
      .when(window()?.platform === "macos" && !window()?.fullscreen && !collapsed, el => el.pl(76))
      .when(!collapsed, el => el.child(div().flex_1()))
      .when(!collapsed, el => el.child(this.button("search", svg("mods/chrome/search.svg").size(15), () => run("mod.open", { name: "picker" }))))
      // On the macOS rail the traffic lights fill the row; the agents list's » unfolds it.
      .when(!(collapsed && window()?.platform === "macos"), el => el.child(this.button("sidebar-toggle", svg("mods/chrome/sidebar.svg").size(15), toggleSidebar)));
  }
}
