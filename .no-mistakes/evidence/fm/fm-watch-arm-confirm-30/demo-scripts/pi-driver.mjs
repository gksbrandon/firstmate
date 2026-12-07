import { existsSync, readFileSync, writeFileSync } from "node:fs";
import { pathToFileURL } from "node:url";
const t0 = Date.now();
let tool = null;
let prompt = "";
let promptAt = 0;
const pi = {
  on() {},
  registerCommand() {},
  registerTool(candidate) { if (candidate.name === "fm_watch_arm_pi") tool = candidate; },
  sendUserMessage: async (message) => { prompt += message; promptAt = Date.now(); },
};
writeFileSync(`${process.env.FM_HOME}/state/.lock`, `${process.pid}\n`);
const mod = await import(pathToFileURL(process.env.PLUGIN).href);
mod.default(pi);
await tool.execute("demo-call", {}, undefined, undefined, {});
for (let i = 0; i < 900 && !prompt; i += 1) await new Promise((r) => setTimeout(r, 100));
const rows = readFileSync(process.env.FM_ARM_LOG, "utf8").trim().split("\n");
const events = existsSync(`${process.env.FM_ARM_LOG}.events`) ? readFileSync(`${process.env.FM_ARM_LOG}.events`, "utf8").trim().split("\n") : [];
console.log(`arm processes launched: ${rows.length} (1 = the wake cycle, the rest are successors)`);
console.log(`successor SIGTERMs by the extension: ${events.filter((e) => e.startsWith("sigterm")).length}`);
console.log(`successors that reached 'watcher: started': ${events.filter((e) => e.startsWith("started")).length}`);
console.log(`wake message delivered after ${((promptAt - t0) / 1000).toFixed(1)}s:`);
console.log(prompt.split("\n").map((l) => `  | ${l}`).join("\n"));
process.exit(0);
