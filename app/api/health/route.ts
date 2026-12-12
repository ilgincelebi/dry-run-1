import { createClient } from "@supabase/supabase-js";
import { NextResponse } from "next/server";

function getSupabase() {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_SECRET_KEY;
  if (!url || !key) {
    throw new Error("SUPABASE_URL or SUPABASE_SECRET_KEY is not set");
  }
  return createClient(url, key, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export async function GET(request: Request) {
  try {
    const supabase = getSupabase();

    const { error: insertError } = await supabase
      .from("preflight_check")
      .insert({ note: `health check at ${new Date().toISOString()} ${new URL(request.url).pathname}` });
    if (insertError) throw insertError;

    const { data, error: selectError } = await supabase
      .from("preflight_check")
      .select("id, note, created_at")
      .order("created_at", { ascending: false })
      .limit(1)
      .single();
    if (selectError) throw selectError;

    return NextResponse.json({ ok: true, latest: data });
  } catch (err) {
    const e = err as { message?: string; code?: string; details?: string; hint?: string };
    const message =
      err instanceof Error
        ? err.message
        : [e?.message, e?.code && `code=${e.code}`, e?.details, e?.hint].filter(Boolean).join(" | ") ||
          JSON.stringify(err);
    return NextResponse.json({ ok: false, error: message }, { status: 500 });
  }
}
