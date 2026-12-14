import { Suspense } from "react";
import { connection } from "next/server";
import { getSeats, summarise, type SeatRow, type Tag } from "@/lib/seats";
import { ActionButton } from "./_components/action-button";

const money = new Intl.NumberFormat("en-GB", { style: "currency", currency: "GBP" });
const dateFmt = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", year: "numeric" });

const TAG_LABEL: Record<Tag, string> = {
  idle: "Idle",
  too_new: "Too new to judge",
  on_leave: "On leave",
  active: "Active",
};
const TAG_ORDER: Record<Tag, number> = { idle: 0, too_new: 1, on_leave: 2, active: 3 };
const VENDOR_LABEL: Record<string, string> = { claude: "Claude", openai: "OpenAI", copilot: "Copilot" };

const css = `
  .sr { max-width: 1040px; margin: 0 auto; padding: 24px 16px 64px; font-family: var(--artifact-font-sans); color: var(--artifact-text-primary); }
  .eyebrow { display: flex; align-items: center; gap: 12px; font-size: 13px; font-weight: 600; letter-spacing: .1em; text-transform: uppercase; color: var(--artifact-text-secondary); margin: 0 0 14px; }
  .eyebrow::before { content: ""; width: 28px; height: 3px; background: var(--artifact-primary-brand); }
  .summary { background: var(--artifact-card); border-top: 3px solid var(--artifact-primary-brand); padding: 24px; }
  .headline { font-size: clamp(1.6rem, 6vw, 2.4rem); font-weight: 300; letter-spacing: -0.02em; color: var(--artifact-heading); margin: 0 0 8px; line-height: 1.15; }
  .headline strong { font-weight: 600; }
  .note { font-size: 13px; color: var(--artifact-text-secondary); margin: 0; }
  .summary-actions { margin-top: 16px; }
  .act { display: inline-flex; flex-wrap: wrap; align-items: center; gap: 8px; }
  .act-btn { font: inherit; font-size: 13px; font-weight: 600; padding: 8px 14px; border-radius: 4px; cursor: pointer; }
  .act-primary { background: var(--artifact-btn-bg); color: var(--artifact-on-brand); border: 1px solid var(--artifact-btn-bg); }
  .act-primary:hover { background: var(--artifact-red-3); border-color: var(--artifact-red-3); }
  .act-ghost { background: var(--artifact-background); color: var(--artifact-text-primary); border: 1px solid var(--artifact-border-dark); }
  .act-ghost:hover { background: var(--artifact-background-mid); }
  .act-msg { font-size: 12px; color: var(--artifact-text-secondary); }
  .row-actions { margin-top: 6px; }
  .list-head { margin: 32px 0 12px; font-size: 1.05rem; font-weight: 600; color: var(--artifact-heading); }
  .row { display: grid; grid-template-columns: 1fr; gap: 6px; padding: 16px; background: var(--artifact-card); margin-bottom: 8px; }
  .row.head { display: none; }
  .row-actions .act-btn { padding: 6px 10px; }
  .holder { font-weight: 600; color: var(--artifact-heading); }
  .email { font-size: 12px; color: var(--artifact-text-secondary); word-break: break-all; }
  .meta { font-size: 13px; color: var(--artifact-text-secondary); display: flex; flex-wrap: wrap; gap: 4px 14px; }
  .chip { display: inline-block; font-size: 11px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; padding: 3px 8px; border-radius: 2px; background: var(--artifact-background); color: var(--artifact-text-secondary); justify-self: start; }
  .chip.idle { background: var(--artifact-primary-brand); color: var(--artifact-on-brand); }
  .empty { padding: 32px 16px; background: var(--artifact-card); text-align: center; color: var(--artifact-text-secondary); }
  @media (min-width: 768px) {
    .row { grid-template-columns: 1.8fr 0.8fr 0.8fr 1fr 1fr 0.9fr 1.6fr; align-items: center; gap: 12px; padding: 12px 16px; }
    .row-actions { margin-top: 0; }
    .row.head { display: grid; background: none; font-size: 12px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--artifact-text-secondary); padding-bottom: 6px; }
    .row .meta { display: block; }
    .row .hide-md { display: block; }
  }
  @media (max-width: 767px) { .row .hide-md { display: none; } }
`;

function fmtDate(iso: string | null) {
  return iso ? dateFmt.format(new Date(iso + "T00:00:00Z")) : "never";
}

export default function Home() {
  return (
    <Suspense fallback={<main className="sr">Loading seats…</main>}>
      <Dashboard />
    </Suspense>
  );
}

async function Dashboard() {
  await connection();
  const rows: SeatRow[] = await getSeats();
  const { idleCount, atRisk, priced } = summarise(rows);
  const sorted = [...rows].sort(
    (a, b) => TAG_ORDER[a.tag] - TAG_ORDER[b.tag] || a.active_days_30 - b.active_days_30,
  );

  return (
    <main className="sr">
      <style>{css}</style>
      <p className="eyebrow">Idle seats · last 30 days</p>

      <section className="summary">
        {rows.length === 0 ? (
          <p className="headline">No seats loaded yet.</p>
        ) : (
          <>
            <p className="headline">
              <strong>{priced ? money.format(atRisk) : "Price not set"}</strong> at risk from{" "}
              <strong>{idleCount}</strong> idle {idleCount === 1 ? "seat" : "seats"} in the last 30 days
            </p>
            <p className="note">Idle means no real prompt in the last 30 days.</p>
          </>
        )}
        <div className="summary-actions">
          <ActionButton label={`Nudge ${idleCount} idle seats`} variant="primary" />
        </div>
      </section>

      {rows.length === 0 ? (
        <div className="empty">No seats loaded yet.</div>
      ) : (
        <>
          <h2 className="list-head">All seats ({rows.length})</h2>
          <div className="row head" aria-hidden="true">
            <div>Holder</div>
            <div>Vendor</div>
            <div>Active days (30)</div>
            <div>Last active</div>
            <div>Tag</div>
            <div>Days since nudge</div>
            <div>Action</div>
          </div>
          {sorted.map((r) => (
            <div className="row" key={r.id}>
              <div>
                <div className="holder">{r.holder_name}</div>
                <div className="email">{r.holder_email}</div>
              </div>
              <div className="meta"><span>{VENDOR_LABEL[r.vendor] ?? r.vendor}</span></div>
              <div className="meta"><span>{r.active_days_30} of 30</span></div>
              <div className="meta"><span>Last active: {fmtDate(r.last_active)}</span></div>
              <div><span className={`chip ${r.tag === "idle" ? "idle" : ""}`}>{TAG_LABEL[r.tag]}</span></div>
              <div className="meta hide-md"><span>Days since nudge: never</span></div>
              <div className="row-actions">
                {r.tag === "idle" ? (
                  <span className="act">
                    <ActionButton label="Nudge" variant="ghost" />
                    <ActionButton label="Reclaim" variant="ghost" />
                  </span>
                ) : null}
              </div>
            </div>
          ))}
        </>
      )}
    </main>
  );
}
