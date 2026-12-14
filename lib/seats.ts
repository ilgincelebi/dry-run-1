import { getSupabase } from "./supabase-server";

export type Tag = "too_new" | "on_leave" | "idle" | "active" | "reclaimed";

export type SeatRow = {
  id: string;
  holder_name: string;
  holder_email: string;
  vendor: string;
  assigned_on: string;
  leave_until: string | null;
  seat_price_gbp: string | number | null;
  active_days_30: number;
  last_active: string | null;
  tag: Tag;
  days_since_nudge: number | null;
};

// Server-only. Throws on any database error; the page turns that into an error state.
export async function getDashboard() {
  const sb = getSupabase();
  const [seats, nudges, reclaims] = await Promise.all([
    sb.from("seat_status_view").select("*"),
    sb.from("nudges").select("seat_id, sent_at"),
    sb.from("reclaims").select("gbp_saved"),
  ]);
  const failure = seats.error ?? nudges.error ?? reclaims.error;
  if (failure) throw new Error(failure.message);

  const lastNudge = new Map<string, number>();
  for (const n of nudges.data ?? []) {
    const t = new Date(n.sent_at).getTime();
    lastNudge.set(n.seat_id, Math.max(t, lastNudge.get(n.seat_id) ?? 0));
  }
  const now = Date.now();
  const rows: SeatRow[] = (seats.data ?? []).map((s) => {
    const t = lastNudge.get(s.id);
    return { ...s, days_since_nudge: t ? Math.floor((now - t) / 86_400_000) : null } as SeatRow;
  });

  const idleRows = rows.filter((r) => r.tag === "idle");
  return {
    rows,
    idle: {
      count: idleRows.length,
      atRisk: idleRows.reduce((sum, r) => sum + Number(r.seat_price_gbp ?? 0), 0),
      priced: idleRows.every((r) => r.seat_price_gbp !== null),
    },
    savedGbp: (reclaims.data ?? []).reduce((sum, r) => sum + Number(r.gbp_saved), 0),
  };
}
