import { spawn } from "node:child_process";
import { type ExtensionAPI, isToolCallEventType } from "@piPackage@";

function checkCommand(
  command: string,
  signal?: AbortSignal,
): Promise<{ status: number | null; stdout: string } | null> {
  return new Promise((resolve) => {
    const timeout = AbortSignal.timeout(5_000);
    const combined = signal ? AbortSignal.any([signal, timeout]) : timeout;
    const child = spawn("@bashPolicyCheck@", {
      stdio: ["pipe", "pipe", "ignore"],
      signal: combined,
    });
    let stdout = "";

    child.stdout.setEncoding("utf8");
    child.stdout.on("data", (chunk: string) => {
      stdout += chunk;
    });
    child.on("error", () => resolve(null));
    child.on("close", (status) => resolve({ status, stdout }));
    child.stdin.on("error", () => {});
    child.stdin.end(command);
  });
}

export default function (pi: ExtensionAPI) {
  const pendingNotes = new Map<string, string>();

  pi.on("tool_call", async (event, ctx) => {
    if (!isToolCallEventType("bash", event)) return;
    const command = event.input.command;
    if (!command) return;

    const signal =
      "signal" in ctx && ctx.signal instanceof AbortSignal
        ? ctx.signal
        : undefined;
    const res = await checkCommand(command, signal);
    if (!res || res.status !== 1 || !res.stdout) return;

    let parsed: unknown;
    try {
      parsed = JSON.parse(res.stdout);
    } catch {
      return;
    }
    if (!parsed || typeof parsed !== "object") return;
    const verdict = parsed as { decision?: unknown; reason?: unknown };
    const reason =
      typeof verdict.reason === "string" ? verdict.reason : undefined;

    if (verdict.decision === "deny") {
      return { block: true, reason };
    }
    if (verdict.decision === "ask") {
      if (!ctx.hasUI) return { block: true, reason };
      const ok = await ctx.ui.confirm(
        "Bash policy",
        `${reason ?? ""}\n\n${command}`,
        { signal },
      );
      if (!ok) return { block: true, reason };
    }
    if (verdict.decision === "note" && reason) {
      pendingNotes.set(event.toolCallId, reason);
    }
  });

  pi.on("tool_result", (event) => {
    const note = pendingNotes.get(event.toolCallId);
    if (!note) return;
    pendingNotes.delete(event.toolCallId);
    return { content: [...event.content, { type: "text", text: note }] };
  });

  pi.on("tool_execution_end", (event) => {
    pendingNotes.delete(event.toolCallId);
  });
}
