import { getSupabase } from "./supabase-server";

export type Tag = "too_new" | "on_leave" | "idle" | "active";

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
};

// Server-only. Reads the Slice 1 rules view with the secret key.
export async function getSeats(): Promise<SeatRow[]> {
  const { data, error } = await getSupabase().from("seat_status_view").select("*");
  if (error) throw new Error(error.message);
  return (data ?? []) as SeatRow[];
}

export function summarise(rows: SeatRow[]) {
  const idle = rows.filter((r) => r.tag === "idle");
  const priced = idle.every((r) => r.seat_price_gbp !== null);
  const atRisk = idle.reduce((sum, r) => sum + Number(r.seat_price_gbp ?? 0), 0);
  return { idleCount: idle.length, atRisk, priced };
}
