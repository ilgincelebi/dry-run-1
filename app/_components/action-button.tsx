"use client";

import { useState } from "react";

// Slice 2: buttons are visible and clickable, but nothing is saved yet (Slice 3).
export function ActionButton({ label, variant }: { label: string; variant: "primary" | "ghost" }) {
  const [message, setMessage] = useState<string | null>(null);
  return (
    <span className="act">
      <button type="button" className={`act-btn act-${variant}`} onClick={() => setMessage("Saving actions arrives in Slice 3.")}>
        {label}
      </button>
      {message && <span className="act-msg" role="status">{message}</span>}
    </span>
  );
}
