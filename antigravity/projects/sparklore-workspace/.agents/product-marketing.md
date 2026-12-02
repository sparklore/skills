# Sparklore Product Marketing Context

> **Authoritative Brief:** [`docs/marketing/product-marketing-brief.md`](../docs/marketing/product-marketing-brief.md)
> **Docs & Locale Index:** [`docs/marketing/README.md`](../docs/marketing/README.md)

## Core Customer Mindset Rule (Read First)

Visitors do **not** know our internal vocabulary ("Quest", "Quest Studio", "The Commons", "The Records Hall", "Workflow Engine") and they do **not** care about our product terminology. They care about **themselves and their children's future**:
- *"Is my kid learning to think independently, or just memorizing for standardized tests?"*
- *"How do I take control of my family's education and teach real-life skills without spending every evening planning lessons and doing paperwork?"*

**Rule:** Always lead with the reader's own problem and desired outcome in plain words. Introduce "quest" as a familiar comparison (*"an interactive learning experience, like a quest in a game"*) only after hooking them on what it does for them.

## One-Line Positioning

- **EN:** Sparklore helps parents, homeschoolers, self-learners, and tutors take control of education—teaching critical thinking and real-world skills through AI-built, game-like learning experiences, backed by an expert community and automatic attendance and record tracking.
- **中文:** Sparklore 帮助渴望教育自主权的父母、在家教育家庭、自主学习者与独立导师，亲手培养下一代的独立思考与真实生活能力——用 AI 把任何学习目标变成像游戏闯关一样的互动体验，配齐专家与同行社区，并自动搞定考勤与学籍档案。

## Target Audiences (Ranked by Priority)

1. **Parents & Homeschoolers Seeking Educational Freedom** — Parents (especially young fathers stepping up as mentors) who want to take ownership of how their kids think, judge, and handle real life outside rigid school curricula.
2. **Self-Directed Learners** — Adults and teens who want to teach themselves practical skills and independent thinking without sitting through passive lectures.
3. **1st- & 2nd-Generation Immigrant Families (Secondary Use Case)** — Families who also want to pass on their language, history, and cultural roots alongside real-world skills.
4. **Independent Tutors & Creators** — Educators and domain experts who build interactive lessons, guide small groups, and deliver clear progress reports to families.

## The 3 Customer-Facing Selling Points

1. **AI-Powered Game-Like Learning** — Type what you want to teach (or learn), and AI turns it into a step-by-step interactive experience—like a quest in a game—mixing screen discovery with real-world hands-on tasks. *(Never lead with the noun "Quest" cold; explain the benefit first.)*
2. **Community & Experts** — You don't have to figure out everything alone. Use proven lessons from experienced parents, tutors, and subject experts, or bring in a mentor when you need one.
3. **Administration Done for You** — Attendance, hours, progress tracking, and portfolio records update automatically in the background while your family learns.

## Primary Call to Action

- **Primary CTA:** `Join the Early Access Waitlist`
- **Secondary CTA:** `See How a Lesson Works` (never `See 3 Example Quests`—visitors don't know what a "quest" is yet).

## Non-Negotiable Copy & Truth Rules

1. **Customer language over company language:** Navigation, headlines, and buttons must use words a first-time visitor already uses (`How It Works`, `Community & Experts`, `Attendance & Records`, `Real Examples`).
2. **No fake data (`no-fake-data`):** Never invent learner counts, fake testimonials, or unverified claims.
3. **Hide internal architecture from users:** Never mention "workflow engine", "DAG", "NATS KV", or "WidgetDSL" in user-facing copy.
4. **Bilingual parity + easy locale growth:** Maintain 1:1 section keys (`[section-id]`) across `docs/marketing/locales/en/` and `docs/marketing/locales/zh/`.
5. **No AI-slop tells:** Avoid contrast reveals ("It's not X, it's Y"), negation lists, trailing pile-ons, self-answered rhetorical questions, colon reveals, and em dashes in short copy.

## Learnings

- **2026-11-15 (Round 1):** Audited live `https://sparklore.app` and identified fake `847K` stats, dead CTAs, and disconnected fantasy `forge.html`.
- **2026-11-15 (Round 2 — Founder Correction):**
  1. **Educational freedom, ownership, and critical thinking** for ourselves and the next generation are the primary hook—cultural/family heritage is a supporting use case for immigrant families, not the headline.
  2. **Visitors don't know what a "quest" is.** Putting "See 3 Example Quests" or internal lore names in buttons/headings confuses people. Always write from the visitor's self-interest first, then explain that our AI turns lessons into an experience *like a quest in a game*.
