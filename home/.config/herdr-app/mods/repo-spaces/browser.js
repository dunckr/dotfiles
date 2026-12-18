// Opens a URL in the browser its folder asks for: a FIREFOX_PROFILE in the
// folder's direnv opens it in that Firefox profile,
// anything else in the default browser. Used by the header's chips (main.js)
// and Cmd-clicked terminal links (link.js).

import { exec, window } from "herdr";

// An app opened from the Dock gets only /usr/bin:/bin, so add where Homebrew puts direnv.
const PATH = 'PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.local/bin:$PATH"';

// The folder's FIREFOX_PROFILE, or null. Only for this machine's folders: the browser runs here.
export async function profileFor(cwd, machine) {
  if (!cwd || machine || window()?.platform !== "macos") return null;
  try {
    const r = await exec("sh", ["-c", `${PATH}; exec direnv exec "$1" sh -c 'printf %s "$FIREFOX_PROFILE"'`, "sh", cwd], { cwd, timeout: 5000 });
    return r.code === 0 && r.stdout.trim() ? r.stdout.trim() : null;
  } catch {
    return null;
  }
}

// Opens url in that profile: a folder (profiles made in Firefox's profile menu
// aren't in profiles.ini by name, so -P can't find them) or a profiles.ini name.
// -n starts Firefox with it; when the profile is already open, Firefox hands
// the URL to it as a new tab.
export const openInProfile = (url, profile) =>
  exec("open", ["-na", "Firefox", "--args", ...(profile.startsWith("/") ? ["--profile", profile] : ["-P", profile]), url]);

export const openDefault = (url) =>
  exec(window()?.platform === "windows" ? "explorer" : window()?.platform === "linux" ? "xdg-open" : "open", [url]);

export async function openUrl(url, cwd, machine) {
  const profile = await profileFor(cwd, machine);
  await (profile ? openInProfile(url, profile) : openDefault(url)).catch(() => {});
}
