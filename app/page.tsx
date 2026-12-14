import { Suspense } from "react";
import { connection } from "next/server";
import { getDashboard } from "@/lib/seats";
import { SeatBoard } from "./_components/seat-board";
import { css } from "./_components/seat-styles";

export default function Home() {
  return (
    <Suspense fallback={<main className="sr">Loading seats…</main>}>
      <Dashboard />
    </Suspense>
  );
}

async function Dashboard() {
  await connection();
  let data;
  try {
    data = await getDashboard();
  } catch (err) {
    // Log the detail on the server only. The page shows a plain message.
    console.error("getDashboard failed", err);
    return (
      <main className="sr">
        <style>{css}</style>
        <div className="error-card" role="alert">
          <h2>Couldn&apos;t load seats</h2>
          <p>The database didn&apos;t respond. Nothing has changed. Try again in a moment.</p>
          <p><a href="/">Try again</a></p>
        </div>
      </main>
    );
  }
  return (
    <main className="sr">
      <style>{css}</style>
      <p className="eyebrow">Idle seats · last 30 days</p>
      <SeatBoard rows={data.rows} idle={data.idle} savedGbp={data.savedGbp} />
    </main>
  );
}
