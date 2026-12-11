import { spawn } from "node:child_process";
import fs from "node:fs";
import path from "node:path";

const localAppData = process.env.LOCALAPPDATA;
if (!localAppData) {
  console.error("LOCALAPPDATA environment variable is not set.");
  process.exit(1);
}

const extraArgs = process.argv.slice(2);
const mcpBatPath = path.join(localAppData, "Roblox", "mcp.bat");

let command;
let args;

if (fs.existsSync(mcpBatPath)) {
  command = "cmd.exe";
  args = ["/c", mcpBatPath, ...extraArgs];
} else {
  const versionsDir = path.join(localAppData, "Roblox", "Versions");
  let latestExe = null;
  let latestMtime = -1;

  if (fs.existsSync(versionsDir)) {
    const entries = fs.readdirSync(versionsDir, { withFileTypes: true });
    for (const entry of entries) {
      if (!entry.isDirectory()) continue;
      const candidate = path.join(versionsDir, entry.name, "StudioMCP.exe");
      try {
        const stat = fs.statSync(candidate);
        if (stat.isFile() && stat.mtimeMs > latestMtime) {
          latestMtime = stat.mtimeMs;
          latestExe = candidate;
        }
      } catch {
        // Ignore missing candidate
      }
    }
  }

  if (!latestExe) {
    console.error(
      `Could not find Roblox Studio MCP shim (${mcpBatPath}) or StudioMCP.exe under ${versionsDir}.`
    );
    process.exit(1);
  }

  command = latestExe;
  args = extraArgs;
}

const child = spawn(command, args, {
  stdio: "inherit",
  windowsHide: true,
});

child.on("error", (err) => {
  console.error(`Failed to launch Roblox Studio MCP: ${err.message}`);
  process.exit(1);
});

child.on("exit", (code, signal) => {
  if (signal) {
    process.exit(1);
  }
  process.exit(code ?? 0);
});
