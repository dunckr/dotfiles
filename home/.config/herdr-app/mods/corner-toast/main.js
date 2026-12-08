// Shows notifications in the top left corner. layouts/desk.json picks this mod
// with "toast": "corner-toast". Herdr opens it where it puts every toast, so that
// copy reopens the notification as a window at the top left and closes itself.
// Toasts stack downwards and close when clicked or after their timeout.
// `herdr-app do mod.open --name corner-toast` posts a test notification.
import { View, div, image } from "gpui-kit";
import { v_flex, h_flex } from "gpui-base";
import { checking, closeOverlay, notify, openOverlay, props, run, setShared, shared, theme } from "herdr";

const DOT = { error: "blocked", warning: "working", success: "done", info: "accent" };
const WIDTH = 244; // inside the 268px sidebar
const HEIGHT = 64;
const LEFT = 12;
const TOP = 40; // below the traffic lights
const GAP = 8;
const TIMEOUT = 8000;
const SLOTS = "corner-toast.slots";

// Open corner toasts as [{ slot, until }]. Shared values persist, so drop any
// whose time is up (one left behind by a restart, say).
const openSlots = () => {
  const now = Date.now();
  return (shared(SLOTS) ?? []).filter((s) => s.until > now);
};

const take = (until) => {
  const used = new Set(openSlots().map((s) => s.slot));
  let slot = 0;
  while (used.has(slot)) slot++;
  setShared(SLOTS, [...openSlots(), { slot, until }]);
  return slot;
};

const release = (slot) => setShared(SLOTS, openSlots().filter((s) => s.slot !== slot));

export default class CornerToast extends View {
  init(_props, cx) {
    if (checking()) return;
    const p = props() ?? {};

    // Opened by hand: post a test notification, which comes back here.
    if (!p.title && !p.corner) {
      notify({ title: "Test notification", body: "Shown in the top left", level: "info" });
      closeOverlay(p.overlay);
      return;
    }

    // Herdr's copy: move the notification to the corner.
    if (!p.corner) {
      const timeout = p.timeout ?? TIMEOUT;
      const slot = take(Date.now() + timeout);
      const { overlay, ...rest } = p;
      openOverlay({
        mod: "corner-toast",
        props: { ...rest, corner: true, slot, timeout },
        kind: "window",
        frame: "none",
        width: WIDTH,
        height: HEIGHT,
        at: { x: LEFT, y: TOP + slot * (HEIGHT + GAP) },
      });
      closeOverlay(overlay);
      return;
    }

    cx.timer.after(p.timeout, () => this.close());
  }

  close() {
    if (this.closed) return;
    this.closed = true;
    const p = props() ?? {};
    release(p.slot);
    closeOverlay(p.overlay);
  }

  render() {
    const t = theme();
    const p = props() ?? {};
    if (!p.corner) return div();
    const text = (value) => div().truncate().child(String(value).split("\n", 1)[0]);
    return h_flex()
      .id("corner-toast")
      .size_full()
      .px(18)
      .gap(12)
      .items_center()
      .rounded(8)
      .border_1()
      .border_color(t.border)
      .bg(t.popover)
      .shadow_lg()
      .cursor_pointer()
      .hover((s) => s.bg(t.hover))
      .on_mouse_down("left", (_e, cx) => cx.stop_propagation())
      .on_click(() => {
        if (p.action?.name) run(p.action.name, p.action.args ?? {});
        this.close();
      })
      .child(p.icon ? image(p.icon).w(18).h(18).flex_none() : div().size(8).rounded(4).flex_none().bg(t[DOT[p.level] ?? "accent"]))
      .child(
        v_flex()
          .flex_1()
          .overflow_hidden()
          .child(text(p.title ?? "").font_semibold().text_size(13).text_color(t.foreground))
          .when(Boolean(p.body), (el) => el.child(text(p.body).text_size(12).text_color(t.muted))),
      );
  }
}
