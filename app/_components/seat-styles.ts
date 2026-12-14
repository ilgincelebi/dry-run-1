export const css = `
  .sr { max-width: 1040px; margin: 0 auto; padding: 24px 16px 64px; font-family: var(--artifact-font-sans); color: var(--artifact-text-primary); }
  .eyebrow { display: flex; align-items: center; gap: 12px; font-size: 13px; font-weight: 600; letter-spacing: .1em; text-transform: uppercase; color: var(--artifact-text-secondary); margin: 0 0 14px; }
  .eyebrow::before { content: ""; width: 28px; height: 3px; background: var(--artifact-primary-brand); }
  .summary { background: var(--artifact-card); border-top: 3px solid var(--artifact-primary-brand); padding: 24px; }
  .headline { font-size: clamp(1.6rem, 6vw, 2.4rem); font-weight: 300; letter-spacing: -0.02em; color: var(--artifact-heading); margin: 0 0 8px; line-height: 1.15; }
  .headline strong { font-weight: 600; }
  .note { font-size: 13px; color: var(--artifact-text-secondary); margin: 0 0 4px; }
  .summary-actions { margin-top: 16px; display: flex; flex-wrap: wrap; gap: 8px; align-items: center; }
  .btn { font: inherit; font-size: 13px; font-weight: 600; padding: 9px 14px; border-radius: 4px; cursor: pointer; border: 1px solid transparent; }
  .btn:disabled { opacity: .45; cursor: not-allowed; }
  .btn-primary { background: var(--artifact-btn-bg); color: var(--artifact-on-brand); border-color: var(--artifact-btn-bg); }
  .btn-primary:hover:not(:disabled) { background: var(--artifact-red-3); border-color: var(--artifact-red-3); }
  .btn-ghost { background: var(--artifact-background); color: var(--artifact-text-primary); border-color: var(--artifact-border-dark); }
  .btn-ghost:hover:not(:disabled) { background: var(--artifact-background-mid); }
  .btn-small { padding: 6px 10px; }
  .hint { font-size: 12px; color: var(--artifact-text-secondary); margin: 0; }
  .panel { margin-top: 16px; padding: 16px; background: var(--artifact-background); border: 1px solid var(--artifact-border-dark); }
  .panel h3 { margin: 0 0 6px; font-size: 1rem; color: var(--artifact-heading); }
  .panel p { margin: 0 0 10px; font-size: 14px; }
  .quote { font-style: italic; color: var(--artifact-text-secondary); border-left: 3px solid var(--artifact-primary-brand); padding-left: 10px; }
  .notice { margin-top: 16px; padding: 12px 16px; font-size: 14px; }
  .notice-ok { background: var(--artifact-card); border-left: 3px solid var(--artifact-seg-3); }
  .notice-err { background: var(--artifact-card); border-left: 3px solid var(--artifact-primary-brand); }
  .selbar { display: flex; flex-wrap: wrap; gap: 8px; align-items: center; justify-content: space-between; margin-top: 24px; padding: 12px 16px; background: var(--artifact-background-mid); }
  .list-head { margin: 32px 0 12px; font-size: 1.05rem; font-weight: 600; color: var(--artifact-heading); }
  .row { display: grid; grid-template-columns: 1fr; gap: 6px; padding: 16px; background: var(--artifact-card); margin-bottom: 8px; }
  .row.head { display: none; }
  .holder { font-weight: 600; color: var(--artifact-heading); }
  .email { font-size: 12px; color: var(--artifact-text-secondary); word-break: break-all; }
  .meta { font-size: 13px; color: var(--artifact-text-secondary); }
  .chip { display: inline-block; font-size: 11px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; padding: 3px 8px; border-radius: 2px; background: var(--artifact-background); color: var(--artifact-text-secondary); justify-self: start; }
  .chip.idle { background: var(--artifact-primary-brand); color: var(--artifact-on-brand); }
  .chip.reclaimed { background: var(--artifact-seg-2); color: var(--artifact-on-dark); }
  .row-actions { display: flex; gap: 6px; flex-wrap: wrap; }
  .cb { width: 18px; height: 18px; margin: 0; }
  .empty, .error-card { padding: 32px 16px; background: var(--artifact-card); text-align: center; color: var(--artifact-text-secondary); }
  .error-card h2 { color: var(--artifact-heading); font-size: 1.2rem; margin: 0 0 8px; }
  .error-card a { color: var(--artifact-accent-text); font-weight: 600; }
  @media (min-width: 768px) {
    .row { grid-template-columns: 0.3fr 1.8fr 0.8fr 0.8fr 1fr 1fr 0.9fr 1.7fr; align-items: center; gap: 12px; padding: 12px 16px; }
    .row.head { display: grid; background: none; font-size: 12px; font-weight: 700; letter-spacing: .08em; text-transform: uppercase; color: var(--artifact-text-secondary); padding-bottom: 6px; }
    .row .m-label { display: none; }
  }
  @media (max-width: 767px) {
    .row .cell-desktop-only { display: none; }
  }
`;
