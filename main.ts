// One Line, No Mercy — Roast Your Codebase
// Writes one merciless roast of a messy codebase to <output>/entry.txt.
// The line names a specific sin (a 2,000-line function, untouched since
// 2019) and lets the twist land through someone else: the manager who
// promotes the mess and hands it a new hire to mentor.
// Deterministic: no input, no clock, no randomness — the same bytes
// every run. Stdlib only.
import { mkdirSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const LINE =
  "The 2,000-line function from 2019 got promoted, and my manager asked it to mentor the new hire.";

const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? "/output";
mkdirSync(outDir, { recursive: true });

// Self-check the kit gate before writing: fail loudly instead of
// shipping an invalid entry if the line ever breaks the rules.
if (LINE.length < 1 || LINE.length > 180) {
  throw new Error(`entry is ${LINE.length} chars, gate needs 1-180`);
}
if (LINE.includes("\n") || LINE.trim().length === 0) {
  throw new Error("entry must be a single non-blank line");
}
writeFileSync(join(outDir, "entry.txt"), LINE, "utf8");
