import { NextResponse } from "next/server";
import { getSupabase } from "@/lib/supabase-server";

export async function GET() {
  const { data, error } = await getSupabase()
    .from("context_documents")
    .select("slug, title, body_md, status, updated_at")
    .order("sort_order", { ascending: true });
  if (error) return NextResponse.json({ ok: false, error: error.message }, { status: 500 });
  return NextResponse.json({ ok: true, documents: data });
}
