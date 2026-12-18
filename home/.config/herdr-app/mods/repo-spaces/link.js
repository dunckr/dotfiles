// Cmd-clicked URLs in a terminal: in the Firefox profile its folder's direnv
// names (see browser.js), else Herdr's usual handling.

import { openInProfile, profileFor } from "./browser.js";

/** @type {import("herdr").HandleLink} */
export async function handleLink({ link, source }) {
  if (link.kind !== "url" || !/^https?:/i.test(link.url)) return "pass";
  const profile = await profileFor(source.cwd, source.machine);
  if (!profile) return "pass";
  await openInProfile(link.url, profile);
  return "handled";
}
