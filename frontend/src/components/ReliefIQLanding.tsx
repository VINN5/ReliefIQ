import { useState, type ReactNode } from "react";
import { Link } from "react-router-dom";
import { MapPinned, Menu, X, ArrowRight } from "lucide-react";
import { tokens, fontImport } from "../lib/theme";
import { getToken } from "../lib/api";

function SourceLine({ children }: { children: ReactNode }) {
  return (
    <span
      className="block text-[12px] leading-snug"
      style={{
        fontFamily: "'IBM Plex Mono', monospace",
        color: tokens.mossDeep,
        letterSpacing: "0.01em",
      }}
    >
      {children}
    </span>
  );
}

function ManualPassage() {
  const [marked, setMarked] = useState(true);
  return (
    <article
      className="relative"
      style={{
        background: tokens.surface,
        boxShadow: `0 0 0 1px ${tokens.border}`,
      }}
    >
      <div
        className="flex items-baseline justify-between gap-4 px-5 sm:px-7 pt-5 pb-4"
        style={{ borderBottom: `1px solid ${tokens.border}` }}
      >
        <p
          className="text-[12px]"
          style={{ fontFamily: "'IBM Plex Mono', monospace", color: tokens.muted }}
        >
          WASH / distribution / household registration
        </p>
        <p
          className="text-[12px] shrink-0"
          style={{ fontFamily: "'IBM Plex Mono', monospace", color: tokens.moss }}
        >
          98% source match
        </p>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-[148px_1fr]">
        <aside
          className="hidden sm:block px-5 pt-6"
          style={{ borderRight: `1px solid ${tokens.border}` }}
        >
          <p
            className="text-[11px] uppercase mb-3"
            style={{
              fontFamily: "'IBM Plex Mono', monospace",
              color: tokens.muted,
              letterSpacing: "0.08em",
            }}
          >
            Margin
          </p>
          <div className="space-y-3">
            <SourceLine>SOP-WASH 4.2 §3.1, p.12</SourceLine>
            <SourceLine>ECHO-2025, p.4</SourceLine>
          </div>
        </aside>

        <div className="px-5 sm:px-7 py-6">
          <p
            className="text-[15px] leading-relaxed mb-5"
            style={{ color: tokens.ink, fontFamily: "'IBM Plex Sans', sans-serif", textWrap: "pretty" }}
          >
            “What’s the process for registering flood-affected households before we distribute emergency kits?”
          </p>
          <p
            className="text-[15px] leading-[1.65]"
            style={{ color: tokens.inkSoft, fontFamily: "'IBM Plex Sans', sans-serif", textWrap: "pretty" }}
          >
            Households must be registered on the standard intake form and checked against the community
            vulnerability list before any kit leaves the store.{" "}
            <button
              type="button"
              onClick={() => setMarked((v) => !v)}
              className="cursor-pointer text-left"
              style={{
                background: marked ? tokens.amberSoft : "transparent",
                boxShadow: marked ? `inset 0 -1px 0 ${tokens.amber}` : "none",
                color: tokens.ink,
                padding: "0 2px",
              }}
            >
              Head-of-household verification is required for every registration
            </button>
            , and a witness signs where ID is missing.
          </p>
          <div className="sm:hidden mt-5 space-y-1.5">
            <SourceLine>SOP-WASH 4.2 §3.1, p.12</SourceLine>
            <SourceLine>ECHO-2025, p.4</SourceLine>
          </div>
          <p className="mt-5 text-[12px]" style={{ color: tokens.muted, fontFamily: "'IBM Plex Mono', monospace" }}>
            {marked ? "Marked passage · click to clear the highlight" : "Highlight cleared · click the sentence to mark it again"}
          </p>
        </div>
      </div>
    </article>
  );
}

const STEPS = [
  {
    n: "01",
    title: "The manuals go in as they are",
    body: "SOPs, donor guidelines and response manuals. Nothing here is used to train an outside model.",
  },
  {
    n: "02",
    title: "Someone asks the way they’d ask a colleague",
    body: "No document name, no keyword list. One question a field officer cannot afford to get wrong.",
  },
  {
    n: "03",
    title: "The answer comes back with the page",
    body: "The clause is marked. The margin names the document, the section and the page, so it can be checked before anyone acts.",
  },
];

const ROLES: { who: string; need: string; ask: string; lead?: boolean }[] = [
  {
    who: "Field officers",
    need: "The procedure now, not the PDF it is buried in.",
    ask: "What has to happen before an emergency kit is handed over?",
    lead: true,
  },
  {
    who: "Program managers",
    need: "Whether this activity still matches the donor rule.",
    ask: "Which indicators does ECHO require on this grant?",
  },
  {
    who: "Operations",
    need: "Procurement and travel answered without a ticket.",
    ask: "What spend needs a second signature?",
  },
  {
    who: "Leadership",
    need: "Where the manuals are failing the people using them.",
    ask: "Which procedures are people searching for and not finding?",
  },
];

const RULES = [
  ["Role-based access", "Field, program and admin roles only see the documents they are allowed to open."],
  ["Drawn from your sources", "An answer that is not in an approved document is not given. The page is always named."],
  ["An audit line for each question", "Question, answer and source are kept so a donor or an auditor can read them later."],
  ["Your files stay yours", "Uploaded manuals are not used to train external models."],
];

export default function ReliefIQLanding() {
  const [menuOpen, setMenuOpen] = useState(false);
  const isSignedIn = Boolean(getToken());

  return (
    <div
      style={{ background: tokens.paper, fontFamily: "'IBM Plex Sans', sans-serif", color: tokens.ink }}
      className="min-h-screen w-full"
    >
      <style>{`
        ${fontImport}
        @media (prefers-reduced-motion: reduce) {
          * { transition: none !important; animation: none !important; }
        }
        .nav-link:hover { color: ${tokens.ink}; }
        .text-btn:hover { color: ${tokens.ink}; }
        .pilot:active { transform: scale(0.98); }
        @media (hover: hover) and (pointer: fine) {
          .pilot:hover { filter: brightness(1.06); }
        }
      `}</style>

      <header
        className="sticky top-0 z-10"
        style={{
          background: "rgba(240,242,236,0.92)",
          borderBottom: `1px solid ${tokens.border}`,
          backdropFilter: "blur(10px)",
        }}
      >
        <div className="max-w-6xl mx-auto px-6 h-14 flex items-center justify-between gap-4">
          <Link to="/" className="flex items-center gap-2 shrink-0" style={{ color: tokens.ink }}>
            <MapPinned size={18} strokeWidth={1.75} style={{ color: tokens.mossDeep }} />
            <span style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, fontSize: "1.05rem" }}>
              ReliefIQ
            </span>
          </Link>
          <nav className="hidden sm:flex items-center gap-7 text-sm" style={{ color: tokens.inkSoft }}>
            <a href="#manual" className="nav-link">The answer</a>
            <a href="#roles" className="nav-link">Who asks</a>
            <a href="#rules" className="nav-link">What is logged</a>
          </nav>
          <div className="flex items-center gap-2">
            {isSignedIn ? (
              <Link
                to="/dashboard"
                className="pilot text-sm px-3.5 py-2"
                style={{ background: tokens.moss, color: "#fff" }}
              >
                Dashboard
              </Link>
            ) : (
              <>
                <Link to="/signin" className="text-btn hidden sm:inline text-sm px-2 py-2" style={{ color: tokens.inkSoft }}>
                  Sign in
                </Link>
                <Link
                  to="/signup"
                  className="pilot text-sm px-3.5 py-2"
                  style={{ background: tokens.moss, color: "#fff" }}
                >
                  Sign up
                </Link>
              </>
            )}
            <button
              type="button"
              onClick={() => setMenuOpen((v) => !v)}
              aria-label={menuOpen ? "Close menu" : "Open menu"}
              className="sm:hidden p-2 -mr-2"
              style={{ color: tokens.ink }}
            >
              {menuOpen ? <X size={20} /> : <Menu size={20} />}
            </button>
          </div>
        </div>
        {menuOpen && (
          <div
            className="sm:hidden px-6 py-4 flex flex-col gap-3 text-sm"
            style={{ borderTop: `1px solid ${tokens.border}`, background: tokens.paper, color: tokens.inkSoft }}
          >
            <a href="#manual" onClick={() => setMenuOpen(false)}>The answer</a>
            <a href="#roles" onClick={() => setMenuOpen(false)}>Who asks</a>
            <a href="#rules" onClick={() => setMenuOpen(false)}>What is logged</a>
            {!isSignedIn && (
              <Link to="/signin" onClick={() => setMenuOpen(false)} style={{ color: tokens.mossDeep }}>
                Sign in
              </Link>
            )}
          </div>
        )}
      </header>

      <section id="manual" className="max-w-6xl mx-auto px-6 pt-14 pb-16 grid lg:grid-cols-[minmax(0,0.9fr)_minmax(0,1.1fr)] gap-10 lg:gap-14 items-start">
        <div className="lg:pt-6">
          <h1
            className="text-[2.35rem] sm:text-5xl leading-[1.05]"
            style={{
              fontFamily: "'Space Grotesk', sans-serif",
              fontWeight: 600,
              letterSpacing: "-0.022em",
              textWrap: "balance",
              color: tokens.ink,
            }}
          >
            The answer is in your SOPs.
            <span className="block mt-2" style={{ color: tokens.mossDeep }}>
              ReliefIQ finds the page.
            </span>
          </h1>
          <p
            className="mt-6 text-base leading-relaxed max-w-[38ch]"
            style={{ color: tokens.inkSoft, textWrap: "pretty" }}
          >
            Field officers, program managers and operations teams ask in plain language. The reply is a marked
            passage from your own manual, with the document and page in the margin.
          </p>
          <div className="mt-8 flex flex-wrap items-center gap-5">
            <a
              href="#pilot"
              className="pilot inline-flex items-center gap-2 px-4 py-3 text-sm"
              style={{ background: tokens.moss, color: "#fff" }}
            >
              Request a pilot <ArrowRight size={15} />
            </a>
            <a href="#how" className="text-btn text-sm" style={{ color: tokens.inkSoft, textDecoration: "underline", textUnderlineOffset: "4px" }}>
              How a question is answered
            </a>
          </div>
        </div>
        <ManualPassage />
      </section>

      <section style={{ borderTop: `1px solid ${tokens.border}`, borderBottom: `1px solid ${tokens.border}` }}>
        <div className="max-w-6xl mx-auto px-6 py-8 grid sm:grid-cols-3 gap-6 sm:gap-10">
          {[
            ["200+ pages", "in one SOP, with the line that matters often past page 100."],
            ["One question", "a field officer cannot guess during an active response."],
            ["The page, named", "every reply cites the document and the page it came from."],
          ].map(([figure, line]) => (
            <p key={figure} className="text-sm leading-relaxed" style={{ color: tokens.muted }}>
              <span
                className="block text-[1.65rem] leading-none mb-2"
                style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, color: tokens.ink, letterSpacing: "-0.02em" }}
              >
                {figure}
              </span>
              {line}
            </p>
          ))}
        </div>
      </section>

      <section id="how" className="max-w-6xl mx-auto px-6 py-16">
        <h2
          className="text-[1.7rem] mb-8 max-w-md"
          style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, letterSpacing: "-0.02em", textWrap: "balance" }}
        >
          From a question to a page someone can open.
        </h2>
        <ol>
          {STEPS.map((step) => (
            <li
              key={step.n}
              className="grid grid-cols-[3.25rem_1fr] gap-4 py-5"
              style={{ borderTop: `1px solid ${tokens.border}` }}
            >
              <span className="text-[12px] pt-1" style={{ fontFamily: "'IBM Plex Mono', monospace", color: tokens.mossDeep }}>
                {step.n}
              </span>
              <div>
                <h3 style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600 }}>{step.title}</h3>
                <p className="mt-1.5 text-sm leading-relaxed max-w-xl" style={{ color: tokens.muted, textWrap: "pretty" }}>
                  {step.body}
                </p>
              </div>
            </li>
          ))}
        </ol>
      </section>

      <section id="roles" style={{ background: tokens.surface, borderTop: `1px solid ${tokens.border}` }}>
        <div className="max-w-6xl mx-auto px-6 py-16">
          <h2
            className="text-[1.7rem] mb-8 max-w-lg"
            style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, letterSpacing: "-0.02em", textWrap: "balance" }}
          >
            Same manuals. Four people who cannot wait for the same answer.
          </h2>
          <ul>
            {ROLES.map((role) => (
              <li
                key={role.who}
                className="grid md:grid-cols-[11rem_1fr_1.15fr] gap-2 md:gap-8 py-5"
                style={{ borderTop: `1px solid ${tokens.border}` }}
              >
                <h3
                  style={{
                    fontFamily: "'Space Grotesk', sans-serif",
                    fontWeight: 600,
                    color: role.lead ? tokens.mossDeep : tokens.ink,
                  }}
                >
                  {role.who}
                </h3>
                <p className="text-sm leading-relaxed" style={{ color: tokens.inkSoft }}>
                  {role.need}
                </p>
                <p className="text-[13px] leading-relaxed" style={{ fontFamily: "'IBM Plex Mono', monospace", color: tokens.muted }}>
                  “{role.ask}”
                </p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section id="rules" className="max-w-6xl mx-auto px-6 py-16">
        <h2
          className="text-[1.7rem] mb-3 max-w-md"
          style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, letterSpacing: "-0.02em", textWrap: "balance" }}
        >
          Built to be read by an auditor, not only by the person who asked.
        </h2>
        <p className="text-sm max-w-md mb-8 leading-relaxed" style={{ color: tokens.muted }}>
          Confidence is not the product. A sentence someone can find again in the original file is.
        </p>
        <ul className="max-w-3xl">
          {RULES.map(([title, body]) => (
            <li key={title} className="py-4" style={{ borderTop: `1px solid ${tokens.border}` }}>
              <h3 className="text-sm" style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600 }}>
                {title}
              </h3>
              <p className="mt-1 text-sm leading-relaxed" style={{ color: tokens.muted }}>
                {body}
              </p>
            </li>
          ))}
        </ul>
      </section>

      <section id="pilot" style={{ background: tokens.mossDeep }}>
        <div className="max-w-6xl mx-auto px-6 py-14 flex flex-col sm:flex-row sm:items-end justify-between gap-6">
          <h2
            className="text-2xl sm:text-[1.85rem] max-w-md leading-tight"
            style={{ fontFamily: "'Space Grotesk', sans-serif", fontWeight: 600, color: "#fff", letterSpacing: "-0.02em", textWrap: "balance" }}
          >
            Put the manuals on the desk before the next response.
          </h2>
          <a
            href="mailto:pilot@reliefiq.local"
            className="pilot inline-flex items-center gap-2 px-5 py-3 text-sm shrink-0"
            style={{ background: tokens.amber, color: tokens.ink }}
          >
            Request a pilot <ArrowRight size={15} />
          </a>
        </div>
      </section>

      <footer
        className="max-w-6xl mx-auto px-6 py-8 flex flex-wrap items-center justify-between gap-3 text-[12px]"
        style={{ color: tokens.muted, fontFamily: "'IBM Plex Mono', monospace" }}
      >
        <span>ReliefIQ · answers from your own manuals</span>
        <span>© {new Date().getFullYear()}</span>
      </footer>
    </div>
  );
}