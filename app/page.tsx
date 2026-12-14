import { Suspense } from "react";
import { connection } from "next/server";
import { getSupabase } from "@/lib/supabase-server";

export default function Home() {
  return (
    <Suspense fallback={<main style={{ padding: 48 }}>Loading context library…</main>}>
      <Library />
    </Suspense>
  );
}

async function Library() {
  await connection();
  const sb = getSupabase();
  const [{ data: docs }, { data: tokens }] = await Promise.all([
    sb.from("context_documents").select("slug, title, body_md, status").order("sort_order"),
    sb.from("design_tokens").select("name, value, theme, grp").eq("grp", "color").eq("theme", "light"),
  ]);

  return (
    <main style={{ maxWidth: 1040, margin: "0 auto", padding: "48px 24px", fontFamily: "var(--artifact-font-sans)", color: "var(--artifact-text-primary)" }}>
      <p style={{ fontSize: 13, fontWeight: 600, letterSpacing: ".1em", textTransform: "uppercase", color: "var(--artifact-text-secondary)" }}>Discovery</p>
      <h1 style={{ fontSize: "2.3rem", fontWeight: 300, color: "var(--artifact-heading)", margin: "8px 0 32px" }}>Seat Reclaim: context library</h1>

      <section>
        {(docs ?? []).map((d) => (
          <article key={d.slug} style={{ background: "var(--artifact-card)", padding: 24, marginBottom: 12, borderTop: "3px solid var(--artifact-primary-brand)" }}>
            <h2 style={{ fontSize: "1.05rem", fontWeight: 600, margin: "0 0 8px", color: "var(--artifact-heading)" }}>{d.title}</h2>
            <pre style={{ whiteSpace: "pre-wrap", margin: 0, fontFamily: "var(--artifact-font-mono)", fontSize: 13, color: "var(--artifact-text-secondary)" }}>{d.body_md}</pre>
          </article>
        ))}
      </section>

      <section style={{ marginTop: 48 }}>
        <h2 style={{ fontSize: "1.6rem", fontWeight: 600, color: "var(--artifact-heading)" }}>Design tokens (light colour)</h2>
        <div style={{ display: "flex", flexWrap: "wrap", gap: 12, marginTop: 16 }}>
          {(tokens ?? []).map((t) => (
            <div key={t.name} style={{ width: 150 }}>
              <div style={{ height: 56, background: t.value, border: "1px solid var(--artifact-border-light)" }} />
              <div style={{ fontSize: 12, marginTop: 4 }}>{t.name.replace("light.", "")}</div>
              <div style={{ fontSize: 12, color: "var(--artifact-text-secondary)" }}>{t.value}</div>
            </div>
          ))}
        </div>
      </section>
    </main>
  );
}
