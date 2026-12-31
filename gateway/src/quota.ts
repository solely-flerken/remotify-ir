import { DurableObject, exports } from "cloudflare:workers";
import { FREE_MONTHLY_LIMIT } from "./config";

// Frees slots of crashed requests. Longer than the Anthropic timeout.
const PENDING_TTL_MS = 5 * 60_000;
const STATE_KEY = "quota";

interface QuotaState {
  month: string;
  used: number;
  /** Reservation id to start time. */
  pending: Record<string, number>;
}

export type Reservation =
  | { ok: true; reservationId: string; left: number; resetsAt: string }
  | { ok: false; left: 0; resetsAt: string };

export interface Settlement {
  left: number;
  resetsAt: string;
}

function monthKey(nowMs: number): string {
  return new Date(nowMs).toISOString().slice(0, 7);
}

function nextMonthStartMs(nowMs: number): number {
  const now = new Date(nowMs);
  return Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 1);
}

function nextMonthStart(nowMs: number): string {
  return new Date(nextMonthStartMs(nowMs)).toISOString();
}

export function quotaFor(deviceId: string) {
  return exports.FreeQuota.get(exports.FreeQuota.idFromName(deviceId));
}

export function quotaHeaders({ left, resetsAt }: Settlement): Record<string, string> {
  return {
    "x-free-generations-limit": String(FREE_MONTHLY_LIMIT),
    "x-free-generations-left": String(left),
    "x-free-generations-reset": resetsAt,
  };
}

/**
 * One Durable Object per device, so its requests are serialised. Its data is
 * deleted at the start of the next month (UTC).
 */
export class FreeQuota extends DurableObject {
  async reserve(): Promise<Reservation> {
    const nowMs = Date.now();
    const state = await this.load(nowMs);
    const resetsAt = nextMonthStart(nowMs);
    if (remaining(state) === 0) return { ok: false, left: 0, resetsAt };

    const reservationId = crypto.randomUUID();
    state.pending[reservationId] = nowMs;
    await this.save(state, nowMs);
    return { ok: true, reservationId, left: remaining(state), resetsAt };
  }

  async settle(reservationId: string, counted: boolean): Promise<Settlement> {
    const nowMs = Date.now();
    const state = await this.load(nowMs);
    delete state.pending[reservationId];
    if (counted) state.used += 1;
    await this.save(state, nowMs);
    return { left: remaining(state), resetsAt: nextMonthStart(nowMs) };
  }

  /** Deletes this device's data once its month is over. */
  async alarm(): Promise<void> {
    await this.ctx.storage.deleteAll();
  }

  private async save(state: QuotaState, nowMs: number): Promise<void> {
    await this.ctx.storage.put(STATE_KEY, state);
    await this.ctx.storage.setAlarm(nextMonthStartMs(nowMs));
  }

  private async load(nowMs: number): Promise<QuotaState> {
    const month = monthKey(nowMs);
    const stored = await this.ctx.storage.get<QuotaState>(STATE_KEY);
    const pending = Object.fromEntries(
      Object.entries(stored?.pending ?? {}).filter(
        ([, startedAt]) => nowMs - startedAt < PENDING_TTL_MS,
      ),
    );
    return { month, used: stored?.month === month ? stored.used : 0, pending };
  }
}

function remaining(state: QuotaState): number {
  return Math.max(0, FREE_MONTHLY_LIMIT - state.used - Object.keys(state.pending).length);
}
