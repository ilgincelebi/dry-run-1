"use client";

import { useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import { nudgeAllIdle, nudgeSeats, reclaimSeats, type Result } from "@/app/actions";
import type { SeatRow } from "@/lib/seats";

const MESSAGE = "You haven't used your AI seat in 30 days. Do you still need it?";
const money = new Intl.NumberFormat("en-GB", { style: "currency", currency: "GBP" });
const TAG_LABEL: Record<string, string> = {
  idle: "Idle",
  too_new: "Too new to judge",
  on_leave: "On leave",
  active: "Active",
  reclaimed: "Reclaimed",
};
const VENDOR_LABEL: Record<string, string> = { claude: "Claude", openai: "OpenAI", copilot: "Copilot" };
const TAG_ORDER: Record<string, number> = { idle: 0, too_new: 1, on_leave: 2, active: 3, reclaimed: 4 };

type Pending =
  | { kind: "nudge"; ids: string[]; title: string; detail: string }
  | { kind: "reclaim"; ids: string[]; title: string; detail: string }
  | { kind: "nudge-all"; ids: string[]; title: string; detail: string };

type Props = {
  rows: SeatRow[];
  idle: { count: number; atRisk: number; priced: boolean };
  savedGbp: number;
};

function price(r: SeatRow) {
  return Number(r.seat_price_gbp ?? 0);
}

export function SeatBoard({ rows, idle, savedGbp }: Props) {
  const router = useRouter();
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const [pending, setPending] = useState<Pending | null>(null);
  const [notice, setNotice] = useState<{ ok: boolean; text: string } | null>(null);
  const [busy, startTransition] = useTransition();

  const idleRows = rows.filter((r) => r.tag === "idle");
  const staleIdle = idleRows.filter((r) => r.days_since_nudge === null || r.days_since_nudge >= 7);
  const selectedIdle = idleRows.filter((r) => selected.has(r.id));
  const selectedValue = selectedIdle.reduce((sum, r) => sum + price(r), 0);
  const sorted = [...rows].sort(
    (a, b) => (TAG_ORDER[a.tag] ?? 9) - (TAG_ORDER[b.tag] ?? 9) || a.active_days_30 - b.active_days_30,
  );

  // Empty and error states that depend on the data.
  if (rows.length === 0) {
    return <div className="empty">No seats loaded yet.</div>;
  }

  function ask(p: Pending) {
    setNotice(null);
    setPending(p);
  }

  function toggle(id: string) {
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  }

  function confirm() {
    if (!pending) return;
    const p = pending;
    startTransition(async () => {
      let res: Result;
      if (p.kind === "nudge-all") res = await nudgeAllIdle();
      else if (p.kind === "nudge") res = await nudgeSeats(p.ids);
      else res = await reclaimSeats(p.ids);
      setNotice(res.ok ? { ok: true, text: res.message } : { ok: false, text: res.error });
      setPending(null);
      if (res.ok && p.kind === "reclaim") setSelected(new Set());
      router.refresh();
    });
  }

  return (
    <>
      <section className="summary" aria-live="polite">
        {idle.count === 0 ? (
          <>
            <p className="headline">No idle seats in the last 30 days.</p>
            <p className="note">Every seat has at least one real prompt, or is tagged too new or on leave.</p>
          </>
        ) : (
          <>
            <p className="headline">
              <strong>{idle.priced ? money.format(idle.atRisk) : "Price not set"}</strong> at risk from{" "}
              <strong>{idle.count}</strong> idle {idle.count === 1 ? "seat" : "seats"} in the last 30 days
            </p>
            <p className="note">Idle means no real prompt in the last 30 days.</p>
          </>
        )}
        <p className="note">
          <strong>{money.format(savedGbp)}</strong> saved by reclaiming
        </p>

        <div className="summary-actions">
          {idle.count === 0 ? (
            <button className="btn btn-primary" disabled type="button">Nothing to nudge</button>
          ) : (
            <button
              className="btn btn-primary"
              type="button"
              disabled={busy || staleIdle.length === 0}
              onClick={() =>
                ask({
                  kind: "nudge-all",
                  ids: staleIdle.map((r) => r.id),
                  title: `Nudge ${staleIdle.length} idle seat(s)?`,
                  detail: "Seats nudged in the last 7 days are skipped. Each seat holder gets this message:",
                })
              }
            >
              Nudge {idle.count} idle {idle.count === 1 ? "seat" : "seats"}
            </button>
          )}
          {idle.count > 0 && staleIdle.length === 0 && (
            <p className="hint">Every idle seat was nudged in the last 7 days.</p>
          )}
        </div>

        {pending && (
          <div className="panel" role="dialog" aria-label={pending.title}>
            <h3>{pending.title}</h3>
            <p>{pending.detail}</p>
            {pending.kind !== "reclaim" && <p className="quote">{MESSAGE}</p>}
            {pending.kind === "reclaim" && (
              <p>This removes {pending.ids.length} seat(s) and saves {money.format(
                rows.filter((r) => pending.ids.includes(r.id)).reduce((s, r) => s + price(r), 0),
              )}.</p>
            )}
            <div className="summary-actions">
              <button className="btn btn-primary" type="button" onClick={confirm} disabled={busy}>
                {busy ? "Saving…" : "Confirm"}
              </button>
              <button className="btn btn-ghost" type="button" onClick={() => setPending(null)} disabled={busy}>
                Cancel
              </button>
            </div>
          </div>
        )}
      </section>

      {notice && (
        <div className={`notice ${notice.ok ? "notice-ok" : "notice-err"}`} role="status">
          {notice.text}
        </div>
      )}

      {selectedIdle.length > 0 && (
        <div className="selbar">
          <span>
            {selectedIdle.length} selected · {money.format(selectedValue)} at risk
          </span>
          <span className="row-actions">
            <button
              className="btn btn-ghost btn-small"
              type="button"
              disabled={busy}
              onClick={() =>
                ask({
                  kind: "nudge",
                  ids: selectedIdle.map((r) => r.id),
                  title: `Nudge ${selectedIdle.length} selected seat(s)?`,
                  detail: "Each selected seat holder gets this message:",
                })
              }
            >
              Nudge selected
            </button>
            <button
              className="btn btn-primary btn-small"
              type="button"
              disabled={busy}
              onClick={() =>
                ask({
                  kind: "reclaim",
                  ids: selectedIdle.map((r) => r.id),
                  title: `Reclaim ${selectedIdle.length} selected seat(s)?`,
                  detail: "Nudging first is optional. A seat can be reclaimed without a nudge.",
                })
              }
            >
              Reclaim selected
            </button>
            <button className="btn btn-ghost btn-small" type="button" onClick={() => setSelected(new Set())}>
              Clear
            </button>
          </span>
        </div>
      )}

      <h2 className="list-head">All seats ({rows.length})</h2>
      <div className="row head" aria-hidden="true">
        <div />
        <div>Holder</div>
        <div>Vendor</div>
        <div>Active (30)</div>
        <div>Last active</div>
        <div>Tag</div>
        <div>Days since nudge</div>
        <div>Action</div>
      </div>

      {sorted.map((r) => {
        const isIdle = r.tag === "idle";
        const lastActive = r.last_active
          ? new Date(r.last_active + "T00:00:00Z").toLocaleDateString("en-GB", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" })
          : "never";
        return (
          <div className="row" key={r.id}>
            <div>
              {isIdle ? (
                <input
                  className="cb"
                  type="checkbox"
                  aria-label={`Select ${r.holder_name}`}
                  checked={selected.has(r.id)}
                  onChange={() => toggle(r.id)}
                  disabled={busy}
                />
              ) : null}
            </div>
            <div>
              <div className="holder">{r.holder_name}</div>
              <div className="email">{r.holder_email}</div>
            </div>
            <div className="meta">{VENDOR_LABEL[r.vendor] ?? r.vendor}</div>
            <div className="meta">{r.active_days_30} of 30</div>
            <div className="meta">{lastActive}</div>
            <div>
              <span className={`chip ${r.tag === "idle" ? "idle" : r.tag === "reclaimed" ? "reclaimed" : ""}`}>
                {TAG_LABEL[r.tag] ?? r.tag}
              </span>
            </div>
            <div className="meta">{r.days_since_nudge === null ? "never" : `${r.days_since_nudge} day(s)`}</div>
            <div className="row-actions">
              {isIdle ? (
                <>
                  <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    disabled={busy}
                    onClick={() =>
                      ask({
                        kind: "nudge",
                        ids: [r.id],
                        title: `Nudge ${r.holder_name}?`,
                        detail: "This seat holder gets this message:",
                      })
                    }
                  >
                    Nudge
                  </button>
                  <button
                    className="btn btn-ghost btn-small"
                    type="button"
                    disabled={busy}
                    onClick={() =>
                      ask({
                        kind: "reclaim",
                        ids: [r.id],
                        title: `Reclaim ${r.holder_name}'s seat?`,
                        detail: `Saves ${money.format(price(r))}. A nudge is not required first.`,
                      })
                    }
                  >
                    Reclaim
                  </button>
                </>
              ) : null}
            </div>
          </div>
        );
      })}
    </>
  );
}
