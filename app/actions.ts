"use server";

import { revalidatePath } from "next/cache";
import { getSupabase } from "@/lib/supabase-server";

export type Result = { ok: true; message: string } | { ok: false; error: string };

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

function cleanIds(ids: string[]) {
  return [...new Set(ids)].filter((id) => UUID.test(id));
}

// Nudge the given seats. Tagged, reclaimed and already-gone seats are skipped by the database.
export async function nudgeSeats(seatIds: string[]): Promise<Result> {
  const ids = cleanIds(seatIds);
  if (ids.length === 0) return { ok: false, error: "No seats selected." };
  const { data, error } = await getSupabase().rpc("nudge_seats", { p_seat_ids: ids, p_skip_within_days: 0 });
  if (error) return { ok: false, error: "Couldn't save the nudge. Nothing was sent. Try again." };
  revalidatePath("/");
  return { ok: true, message: `Nudged ${data} of ${ids.length} selected seat(s). Tagged seats were skipped.` };
}

// Nudge every idle seat not nudged in the last 7 days.
export async function nudgeAllIdle(): Promise<Result> {
  const sb = getSupabase();
  const { data: idle, error } = await sb.from("seat_status_view").select("id").eq("tag", "idle");
  if (error) return { ok: false, error: "Couldn't load idle seats. Try again." };
  const ids = (idle ?? []).map((r) => r.id as string);
  if (ids.length === 0) return { ok: false, error: "No idle seats to nudge." };
  const { data, error: nudgeError } = await sb.rpc("nudge_seats", { p_seat_ids: ids, p_skip_within_days: 7 });
  if (nudgeError) return { ok: false, error: "Couldn't save the nudges. Nothing was sent. Try again." };
  revalidatePath("/");
  return { ok: true, message: `Nudged ${data} idle seat(s). Seats nudged in the last 7 days were skipped.` };
}

// Reclaim idle seats, with or without a prior nudge.
export async function reclaimSeats(seatIds: string[]): Promise<Result> {
  const ids = cleanIds(seatIds);
  if (ids.length === 0) return { ok: false, error: "No seats selected." };
  const { data, error } = await getSupabase().rpc("reclaim_seats", { p_seat_ids: ids });
  if (error) return { ok: false, error: "Couldn't reclaim the seats. Nothing changed. Try again." };
  const row = Array.isArray(data) ? data[0] : data;
  if (!row || row.reclaimed_count === 0) return { ok: false, error: "None of the selected seats are idle any more." };
  revalidatePath("/");
  return {
    ok: true,
    message: `Reclaimed ${row.reclaimed_count} seat(s), saving £${Number(row.saved_gbp).toFixed(2)}.`,
  };
}
