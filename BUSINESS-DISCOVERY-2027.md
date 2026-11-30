# AUTONOMOUS BUSINESS DISCOVERY 2027 — Abschlussbericht

**Erstellt:** 2026-11-30 · **Modus:** reine Erkundung & Empfehlung (kein Bau, kein Deploy, keine Käufe, kein Veröffentlichen)
**Umgebung:** Claude Code (Cloud-Container, Opus 4.8) · Arbeitsverzeichnis `/home/user/Nate` · Branch `claude/autonomous-business-discovery-15odif`
**Methodik-Hinweis:** Verifizierte Fakten sind als **[V]** markiert, Annahmen/Projektionen als **[A]**. Es werden keine Umsätze, Integrationen oder Testergebnisse erfunden.

---

## A. SYSTEM-INVENTAR (verifizierte Zählungen)

Alle Zahlen stammen aus Dateisystem-Scans (`find`/`python3`) bzw. aus dem autoritativen Verbindungsstatus dieser Session.

| Kategorie                                           | Rohzahl                 | Eindeutig / nutzbar          | Quelle                                     |
| --------------------------------------------------- | ----------------------- | ---------------------------- | ------------------------------------------ |
| **Installierte Plugins (Marketplaces)**             | 99 `plugin.json`        | **~95 eindeutige Namen** [V] | `find ~/.claude/plugins -name plugin.json` |
| **Skills (Plugin-`SKILL.md`)**                      | 2 072 Dateien [V]       | stark dupliziert (s. u.)     | `find ... -name SKILL.md`                  |
| **Skills (User-Level)**                             | 38 [V]                  | 38                           | `~/.claude/skills`                         |
| **Agenten (`agents/*.md`)**                         | 1 537 Dateien [V]       | stark dupliziert             | `find ... -path '*/agents/*.md'`           |
| **Commands (`commands/*.md`)**                      | 1 736 Dateien [V]       | stark dupliziert             | `find ... -path '*/commands/*.md'`         |
| **MCP-Server (diese Session verbunden & nutzbar)**  | ~18 [V]                 | s. Liste unten               | Session-Status                             |
| **MCP-Server (Auth erforderlich, nicht verbunden)** | ~31 [V]                 | 0 nutzbar                    | Session-Status                             |
| **MCP-Server (Verbindung fehlgeschlagen)**          | ~11 [V]                 | 0 nutzbar                    | Session-Status                             |
| **GitHub-Repositories (Scope dieser Session)**      | 1 (`nate8645/nate`) [V] | +`add_repo` nachladbar       | System-Scope                               |
| **Persistente Projekte im Arbeitsverzeichnis**      | 2 [V]                   | JAVIER, ULTRA                | `ls /home/user/Nate`                       |

### Wichtiger Ehrlichkeits-Hinweis zur Duplikation

Die Zahlen 2 072 / 1 537 / 1 736 sind **massiv aufgebläht durch Mehrfach-Bündelung**. Meta-Plugins wie `nate-suite`, `ecc`, `everything-code`, `omniroute`, `agents-collection` und `code-official-plugins` verpacken dieselben Agenten/Skills unter mehreren Namensräumen neu (z. B. existiert `code-reviewer` dutzendfach). Die Zahl **eindeutig sinnvoll verfügbarer Fähigkeiten liegt eher im niedrigen Hunderterbereich**, nicht bei Tausenden. → Das ist zugleich die größte Token-/Latenz-Optimierungschance (Abschnitt B).

### MCP-Server, die in dieser Session wirklich verbunden sind [V]

Anthropic_Economic_Index · Claude_Docs · **Shopify** · **Higgfield (Higgsfield)** · **GitHub** (2 Namensräume) · **Gmail** · **Google Drive** · Coinbase · Pump_fun · Vembit · context7 (Doku) · serena (semantischer Code) · playwright (Browser) · chrome-devtools · comfyui · firebase · mcp-search (Memory-Suche) · claude-code-remote (Orchestrierung).

### Verbunden, aber Login nötig (nicht nutzbar bis OAuth) [V]

Notion, Slack, Figma, Canva, Linear, Atlassian/Jira, Salesforce, HubSpot*, Apollo, Calendly, Crunchbase, Klaviyo, Ahrefs, SimilarWeb, Amplitude, Supermetrics, Monday, Microsoft-365 u. a. (*HubSpot/Asana/BigQuery/Zoom/Discord/Terraform: Verbindung technisch fehlgeschlagen).

### Modelle [V]

Claude Opus 4.8 (aktive Session), Sonnet/Haiku-Familie via Agent-SDK; Anthropic API als Engine (`ANTHROPIC_API_KEY` wird z. B. von JAVIER genutzt). Keine lokalen LLMs verifiziert aktiv (Plugins `local-llm-free`, Ollama-Muster vorhanden, aber **nicht** als laufend bestätigt).

---

## B. TOKEN-OPTIMIERUNG (Phase 1)

### B.1 Vorhandene Token-/Kontext-Spar-Werkzeuge — Status

| Werkzeug                                              | Zweck                                                                 | Status                                                        | Beweis                                                                       |
| ----------------------------------------------------- | --------------------------------------------------------------------- | ------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| **claude-mem**                                        | Persistentes Projekt-Gedächtnis, Auto-Kontext-Injektion ab 2. Session | **VERIFIZIERT & AKTIV** [V]                                   | SessionStart-Hook feuerte; Dienst antwortet `HTTP 200` auf `localhost:37700` |
| **context7** (MCP)                                    | Aktuelle Library-/API-Doku on demand statt Raten/Große-Reads          | **VERIFIZIERT verbunden** [V]                                 | Tools geladen                                                                |
| **serena** (MCP)                                      | Symbol-genaues Code-Retrieval statt ganzer Dateien                    | **VERIFIZIERT verbunden** [V]                                 | Schema geladen                                                               |
| **mcp-search / mem** (MCP)                            | `smart_search`, Corpus-Index, Timeline über frühere Arbeit            | **VERIFIZIERT verbunden** [V]                                 | Tools geladen                                                                |
| **ToolSearch + Deferred Tools**                       | MCP-Tool-Schemas werden _verzögert_ geladen statt alle im Prompt      | **VERIFIZIERT aktiv** [V]                                     | Harness lädt Schemas nur bei Bedarf                                          |
| **Subagenten** (Explore, fork, Plan, general-purpose) | Schwere Suche auslagern; deren Tool-Output bleibt aus Hauptkontext    | **VERIFIZIERT verfügbar** [V]                                 | Agent-Typen gelistet                                                         |
| **Prompt-Caching**                                    | 1-h-Cache-TTL der Session senkt wiederholte Input-Kosten              | **aktiv (Plattform)** [V]                                     | im System-Prompt dokumentiert                                                |
| repomix / graphify                                    | Repo-Packing bzw. Wissensgraph für Beziehungsfragen                   | installiert [V], ungetestet                                   | Plugin vorhanden                                                             |
| **mem0** (MCP)                                        | Agent-Memory-Dienst                                                   | **DEFEKT** [V] — HTTP 401, braucht API-Key von app.mem0.ai    | Session-Fehler                                                               |
| Vektor-DBs (chroma, weaviate, meilisearch, typesense) | RAG/semantische Suche                                                 | installiert [V], **nicht verbunden** (keine laufende Instanz) | nur Plugin                                                                   |

### B.2 Priorisierter Token-Optimierungsplan (ohne erfundene Prozente)

> Es werden **keine Einsparquoten in %** behauptet. Belastbare Zahlen erfordern A/B-Messung (Input/Output-Tokens vor/nach) — bisher **nicht gemessen**. Reihenfolge = erwarteter Hebel bei geringstem Risiko.

1. **Deterministische Skripte statt Inferenz** (sofort, risikolos): Datei-/Repo-Fakten via `find`/`grep`/`python3` statt Dateien einzulesen. In diesem Audit konsequent genutzt — ganze Verzeichnisbäume wurden gezählt, nicht gelesen.
2. **claude-mem nutzen** (aktiv): Projektwissen ab 2. Session automatisch injiziert → keine Wiederholung bereits erarbeiteter Fakten. Empfehlung: einmalig `/learn-codebase` für die zwei Projekte.
3. **serena für Code, context7 für Doku**: symbol-/doku-gezielt lesen statt ganze Dateien bzw. statt veraltetes Raten.
4. **Gezielte Subagenten** für breite Suchen (ihr Tool-Output verlässt den Hauptkontext).
5. **Smart Model Routing**: günstige/Routineschritte auf Sonnet/Haiku, Opus nur für Synthese/Architektur (Agent-SDK erlaubt Modell-Override pro Subagent).
6. **Plugin-Entschlackung** (größter struktureller Hebel): Die ~95 Plugins mit massiver Duplikation erhöhen Tool-Definitions-Overhead, Auswahl-Latenz und Fehlerrate. Empfehlung (nur nach Freigabe): redundante Meta-Bundles deaktivieren, Kernset behalten. **Nicht ohne Zustimmung ausgeführt** (Regel: keine Integrationen ändern).
7. **mem0 reparieren oder fallenlassen**: entweder gültigen Key hinterlegen (Kosten prüfen) oder deaktivieren — claude-mem deckt den Memory-Zweck bereits kostenlos ab.

**Verifizierte Fähigkeiten (Token):** claude-mem, context7, serena, mcp-search, ToolSearch-Deferral, Subagenten, Prompt-Caching.
**Fehlende/ungenutzte:** laufende Vektor-DB für großes RAG; gemessenes Kosten-Tracking; funktionierendes mem0.

---

## C. BUSINESS-FÄHIGKEITS-MATRIX

Legende: ✅ heute automatisierbar · ⚙️ teils (Setup/Auth nötig) · 🔒 Freigabe/Mensch nötig · ❌ Lücke

| Fähigkeit                       | Status | Werkzeug / Hinweis                                                       |
| ------------------------------- | ------ | ------------------------------------------------------------------------ |
| Marktrecherche / Wettbewerb     | ✅     | WebSearch, context7, Economic-Index-MCP                                  |
| Produktentdeckung / Validierung | ✅     | WebSearch + Shopify-Analytics                                            |
| Softwareentwicklung             | ✅     | Claude + serena + ~Dutzende Dev-Agenten                                  |
| Website / Landing Page          | ✅     | Artifacts, Shopify-Themes, Higgsfield `create_website`                   |
| SaaS-Entwicklung                | ✅     | Claude, FastAPI-Muster (JAVIER als Vorlage)                              |
| SEO                             | ⚙️     | SEO-Skills vorhanden; Ahrefs/SimilarWeb brauchen Login                   |
| Content-Erzeugung (Text)        | ✅     | Claude + Content-Skills                                                  |
| Bild-Generierung                | ✅     | **Higgsfield MCP** (verbunden, hat Guthaben-Konto), comfyui              |
| Video-Generierung               | ✅     | **Higgsfield** (generate_video, Ads-Studio, AI-Influencer)               |
| Digitale Produkte erstellen     | ✅     | **Shopify MCP** `create-digital-product`, Claude, Higgsfield             |
| Kundenakquise (organisch/Ads)   | ⚙️     | Higgsfield Meta-Ads; organisch via SEO/Content (kein Cold Calling nötig) |
| Kundensupport                   | ⚙️     | Gmail-MCP + Claude; Chat-Widget baubar                                   |
| **Zahlungsabwicklung**          | ✅     | **Shopify Payments nativ** (Checkout, intl.); Coinbase (Krypto)          |
| Analytics                       | ✅     | Shopify `run-analytics-query`, Economic-Index                            |
| Automatisiertes Deployment      | ✅     | GitHub + **Render free tier** (durch JAVIER `render.yaml` bewiesen)      |
| Business-Monitoring (mobil)     | ✅     | **JAVIER-PWA** als Vorlage (iPhone-Dashboard)                            |
| Security                        | ✅     | mehrere Security-Review-Agenten/-Skills                                  |
| Buchhaltung                     | ❌/🔒  | keine verifizierte Integration; manuell/extern                           |
| Workflow-Orchestrierung         | ✅     | **ULTRA ENTERPRISE OS** (10 Agenten), nate-os, Agent-SDK                 |
| Onboarding-Automation           | ✅     | Shopify (digitale Lieferung automatisch nach Kauf)                       |

**Fazit:** Für ein **digitales Produkt- bzw. Micro-SaaS-Geschäft über Shopify** sind Zahlung, Checkout, Lieferung, Onboarding, Deployment, Content, Bild/Video und ein mobiles Dashboard **bereits vorhanden und großteils verifiziert**. Das ist der entscheidende Befund.

---

## D. TOP 15 GESCHÄFTSCHANCEN (transparent bewertet)

**Scoring:** 14 Kriterien, je 0–10, Summe normiert auf 0–100. Kriterien: Tool-Passung, Automatisierungsgrad, Startkosten, Betriebskosten, Token-Effizienz, Nachfrage, Wettbewerb(invers), Akquise-Leichtigkeit, Time-to-Launch, Time-to-Revenue, Recurring-Potenzial, Skalierbarkeit, techn. Einfachheit, Rechts-/Betriebsrisiko(invers). Scores sind **Experteneinschätzung [A]** auf Basis der verifizierten Fähigkeiten — keine Umsatzversprechen.

| #   | Idee                                                                                                                 |  Score | Kurzbegründung                                                                                                                       |
| --- | -------------------------------------------------------------------------------------------------------------------- | -----: | ------------------------------------------------------------------------------------------------------------------------------------ |
| 1   | **KI-generierte digitale Produkte im eigenen Shopify-Store** (Templates, Asset-/Prompt-Packs, Druckvorlagen, Guides) | **86** | Jede harte Vorgabe erfüllt: CHF 0 Start, Zahlung+Lieferung+Onboarding bereits in Shopify, voll automatisierbar, intl., kein Outreach |
| 2   | **Vertikale Micro-SaaS für kleine Shopify-Händler (<50 k$/J)** (z. B. KI-Produkttexte/SEO/Alt-Text-App)              |     82 | Belegte Marktlücke: 40 % der Shops <50 k$/J, meiste Apps zielen auf 500 k$+; Recurring; aber App-Review + mehr Bau                   |
| 3   | **Productized AI-Ad-Creative / UGC-Ads-Abo** (Higgsfield-getrieben)                                                  |     78 | Higgsfield verbunden; hohe Nachfrage; aber QA-Aufwand, Wettbewerb                                                                    |
| 4   | **Nischen-Digitalprodukt-Marke via POD + KI-Design**                                                                 |     74 | Automatisierbar, intl.; physische Logistik = POD-Partner, dünnere Marge                                                              |
| 5   | **SEO-/Content-Site mit programmatischem Longtail (KI)** + Affiliate/Ads                                             |     71 | Token-günstig skalierbar; aber langsame Monetarisierung (3–6 Mt.)                                                                    |
| 6   | **KI-„Done-for-you“-Produktbeschreibungs-Service für Händler**                                                       |     70 | Schneller Umsatz möglich; teils manuell, Akquise nötig                                                                               |
| 7   | **Abo-Datenprodukt / Report-as-a-Service** (kuratierte Nischen-Insights)                                             |     68 | Recurring, automatisierbar; Nachfrage nischenabhängig                                                                                |
| 8   | **Shopify-Theme-/Section-Marktplatz-Produkte**                                                                       |     66 | Einmal bauen, oft verkaufen; Wettbewerb hoch                                                                                         |
| 9   | **KI-Chatbot-Widget-SaaS für KMU-Sites**                                                                             |     64 | Recurring; aber Support-Last, Wettbewerb, Infra-Kosten steigen                                                                       |
| 10  | **Prompt-/Workflow-Pack-Shop (für Claude/ChatGPT-Nutzer)**                                                           |     63 | Sehr günstig; Produktlebensdauer/Commoditisierung riskant                                                                            |
| 11  | **Faceless-Content-Kanal (Higgsfield-Video) + Monetarisierung**                                                      |     58 | Belegt: Umsatz langsam/ungleichmäßig, hohe Konkurrenz                                                                                |
| 12  | **API-as-a-Business (eng umrissene KI-Funktion via x402/Pay-per-call)**                                              |     57 | Spannend (x402/Coinbase-MCP), aber Nachfrage unbewiesen, techn. Reife                                                                |
| 13  | **Lokaler KMU-Website-+Automations-Service (Schweiz)**                                                               |     54 | Hohe Zahlungsbereitschaft; aber Outreach/Cold-Akquise nötig → Vorgabe verletzt                                                       |
| 14  | **Krypto-/Trading-Signal-Tool** (Pump_fun/Vembit/Coinbase MCPs)                                                      |     42 | Hohes Rechts-/Reputationsrisiko, Eignungsgrenzen, nicht „legal & nachhaltig“-robust                                                  |
| 15  | **Genereller „AI-Agency“-Dienst**                                                                                    |     40 | Zu breit, Outreach-lastig, geringe Differenzierung                                                                                   |

### Pflicht-Detailfelder (für die drei Finalisten in Abschnitt E ausgeführt)

Für Idee 1–3 sind unten erläutert: _Was wird verkauft · Wer zahlt · Warum · Discovery · Umsatzmechanik · Was Agenten automatisieren · wiederverwendbare Tools · fehlende Integrationen · Startkosten · monatl. Kosten · Mensch-Anteil · Launch-Timeline · Hauptrisiken · Nachfrage-Validierung_.

---

## E. TOP-3-FINALISTEN — Detailvergleich

### Finalist 1 (SIEGER): KI-generierte digitale Produkte im eigenen Shopify-Store

- **Verkauft:** herunterladbare digitale Güter einer klaren Nische (z. B. Design-/Template-Packs, Planer, Prompt-/Asset-Bibliotheken, Mini-Guides). Marginalkosten pro Verkauf ≈ 0.
- **Wer zahlt & warum:** intl. Endkund:innen/Prosumer, die Zeit sparen und ein fertiges, hübsches Ergebnis wollen.
- **Discovery:** SEO/Produkt-Listings, Pinterest/organisch, später Higgsfield-Ads — **kein Cold Calling**.
- **Umsatzmechanik:** Shopify-Checkout (einmalig + optional Abo/Mitgliedschaft für neue Packs → Recurring).
- **Agenten automatisieren:** Nischen-/Keyword-Recherche, Produkterstellung (Claude+Higgsfield), Listing-Texte, SEO, Mockups, Veröffentlichung via Shopify-MCP, Support-Entwürfe (Gmail-MCP).
- **Wiederverwendbare Tools [V]:** Shopify-MCP (`create-/publish-digital-product`, Analytics), Higgsfield (Bild/Video), bestehender Store **MeowUfo** als Dogfood, JAVIER-PWA als Mobil-Dashboard.
- **Fehlende Integrationen:** eigentlich keine harte Lücke; optional Pinterest-API, dedizierte digitale-Produkt-App im Store aktivieren.
- **Startkosten:** CHF 0 (Shopify-Store existiert; Domain optional). **Monatl.:** Shopify-Plan (vorhanden) + API-Token (gering, nutzungsabhängig).
- **Mensch-Anteil:** Freigabe von Nische, Preis, Veröffentlichung; QA der Produkte.
- **Launch-Timeline [A]:** 7–14 Tage bis erste Listings live.
- **Hauptrisiken:** Traffic/Discovery (nicht Bau!), Commoditisierung, Marken-/Urheberrecht bei KI-Assets.
- **Validierung vor Bau:** 3–5 Pilot-Listings, Shopify-Analytics auf Impressions/Conversion prüfen, 2 Wochen Signal sammeln.

### Finalist 2: Vertikale Micro-SaaS für kleine Shopify-Händler

- **Verkauft:** Abo-App, die ein wiederkehrendes, umsatznahes Händler-Problem löst (z. B. KI-Produkttexte + SEO/Alt-Text, oder Mini-Analytics für Sub-50 k$-Shops — belegte Marktlücke).
- **Wer zahlt:** kleine Shopify-Händler; **warum:** Zeitersparnis + mehr Conversion. **Recurring** von Natur aus.
- **Discovery:** Shopify App Store (Kategorie-Suche) = eingebauter Vertrieb, kein Outreach.
- **Agenten automatisieren:** Entwicklung (serena/Claude), Doku, QA, Marketing-Listing.
- **Wiederverwendbar [V]:** Shopify GraphQL-MCP, FastAPI-Muster aus JAVIER, Render-Deploy.
- **Fehlende Integrationen:** **Shopify-Partner-Account + App-Review** (Freigabe/Zeit), Abrechnung via Shopify Billing API.
- **Startkosten:** CHF 0–gering. **Monatl.:** Hosting (Render free→bezahlt bei Last) + API.
- **Mensch-Anteil:** Partner-Account, App-Einreichung, Support.
- **Launch-Timeline [A]:** 3–6 Wochen (inkl. Review).
- **Hauptrisiken:** Review-Dauer, Wettbewerb, Support-Last, Infra-Kosten bei Skalierung.
- **Validierung:** App-Store-Suchvolumen + Konkurrenz-Pricing prüfen; 10 Händler-Interviews/Waitlist.

### Finalist 3: Productized AI-Ad-Creative / UGC-Ads-Abo

- **Verkauft:** monatliches Paket KI-generierter Ad-Creatives/UGC-Videos für E-Com-Marken (Higgsfield Ads-Studio/AI-Influencer).
- **Umsatz:** Abo (Recurring). **Discovery:** Portfolio/Showreel organisch + Higgsfield-Meta-Ads.
- **Wiederverwendbar [V]:** Higgsfield-MCP (verbunden, Ads-Studio, AI-Influencer, Video), Shopify für Billing.
- **Fehlende Integrationen:** Creative-Guthaben-Budgetierung, QA-Pipeline.
- **Startkosten:** CHF 0 Setup; **variable Kosten pro Creative** (Higgsfield-Guthaben → Zero-Cost-Guard beachten).
- **Mensch-Anteil:** Creative-QA, Markenabstimmung.
- **Launch-Timeline [A]:** 1–2 Wochen.
- **Hauptrisiken:** Guthaben-/Stückkosten, Qualitätskonsistenz, Wettbewerb, Plattform-Richtlinien.

| Kriterium              | F1 Digitalprodukte | F2 Micro-SaaS     | F3 Ad-Creative          |
| ---------------------- | ------------------ | ----------------- | ----------------------- |
| CHF-0-Start            | ✅ voll            | ✅ fast           | ⚙️ variable Stückkosten |
| Umsatz in 30 Tagen [A] | realistisch        | eher 30–45 T      | realistisch             |
| Automatisierungsgrad   | sehr hoch          | hoch              | mittel (QA)             |
| Fehlende Infrastruktur | ~keine             | Partner+Review    | Kostenkontrolle         |
| Recurring              | via Abo-Packs      | nativ (stärkster) | nativ                   |
| Skalierungsdecke       | mittel             | **hoch**          | mittel                  |

---

## F. GESAMTSIEGER & Begründung

### 🏆 Sieger: **Finalist 1 — KI-generierte digitale Produkte im eigenen Shopify-Store**

**Warum besser zur _tatsächlichen_ Umgebung passend als die Alternativen:**

1. **Nahezu null fehlende Infrastruktur [V].** Zahlung, Checkout, internationaler Verkauf, automatische Lieferung und Onboarding liefert das **bereits verbundene Shopify-MCP** samt existierendem Store (MeowUfo). F2 braucht zusätzlich Partner-Account + App-Review; F3 hat variable Stückkosten.
2. **Erfüllt jede harte Vorgabe:** CHF 0 Start, minimale Fixkosten, international, kein Cold Calling, automatische Lieferung/Onboarding/Zahlung, mobiles Management möglich (JAVIER-Muster), Recurring über Abo-Packs, legal & nachhaltig.
3. **Zero-Cost-Guard-konform:** Marginalkosten pro Verkauf ≈ 0; KI-Produktion via Anthropic-API (gering) + Higgsfield **nur mit Freigabe** (Guthaben).
4. **Schnellstes belastbares Umsatzsignal:** Engpass ist Discovery, nicht Bau — und Discovery lässt sich mit 3–5 Pilot-Listings messbar testen, bevor skaliert wird.
5. **Token-effizient:** Produkt- und Listing-Erstellung sind kurze, cache-freundliche, teils deterministische Jobs; keine schwere Dauer-Infrastruktur.

> Kein Einkommensversprechen. Erfolg hängt an Nische + Traffic und muss validiert werden.

---

## G. FINANZPLAN (Annahmen offengelegt)

| Posten                                     | Betrag                             | Typ                                   |
| ------------------------------------------ | ---------------------------------- | ------------------------------------- |
| Startkapital                               | **CHF 0**                          | verifiziert (Store + Tools vorhanden) |
| Domain (optional)                          | CHF ~15/Jahr                       | optional                              |
| Shopify-Plan                               | bestehend                          | bereits bezahlt                       |
| Anthropic-API (Produkt-/Listing-Erzeugung) | gering, nutzungsabhängig           | variabel                              |
| Higgsfield-Guthaben (nur mit Freigabe)     | **CHF 0 ohne Freigabe**            | Zero-Cost-Guard                       |
| Hosting                                    | CHF 0 (nur falls Zusatz-App nötig) | Render free                           |

**Break-even-Annahme [A]:** Da Fixkosten ~CHF 0, liegt Break-even faktisch beim **ersten Verkauf minus Transaktionsgebühr**. Jeder weitere Verkauf ist nahezu reine Marge (digital).

**Umsatz-Szenarien [A] (Projektion, NICHT garantiert):**

- _Konservativ:_ wenige Verkäufe/Monat → zweistelliger CHF-Bereich; dient v. a. der Validierung.
- _Moderat:_ etablierte Nische + stetiger Traffic → niedriger drei- bis mittlerer dreistelliger CHF-Bereich/Monat.
- _Optimistisch (mit Abo-Packs + Ads):_ vierstellig/Monat möglich — **nur** bei bewiesener Nachfrage und laufendem Marketing.

**Token-Verbrauchsschätzung [A]:** Produkterstellung = kurze Generierungsjobs (günstig); teuerster Posten ist wiederholte Marktrecherche → durch claude-mem + deterministische Skripte minimierbar. Exakte Zahlen erfordern Messung (noch nicht erhoben).

---

## H. NÄCHSTE SCHRITTE (freigabebereit — nichts wird ohne Ihr OK gebaut)

**7-Tage-Fahrplan (Vorschlag, wartet auf Freigabe):**

1. **Tag 1:** Nische + 1 Produkttyp wählen (3 Kandidaten vorlegen, Sie entscheiden).
2. **Tag 1–2:** Nachfrage prüfen (WebSearch + Shopify-Analytics, kostenlos).
3. **Tag 2–4:** 3–5 Pilot-Produkte erzeugen (Claude; Higgsfield-Bilder **nur mit Freigabe**).
4. **Tag 4–5:** Listings + SEO-Texte; im Store als Entwurf anlegen (**Veröffentlichen erst mit Ihrem OK**).
5. **Tag 5–7:** optional Mobil-Dashboard (JAVIER-Muster) zur Verkaufsüberwachung.

**30-Tage-Fahrplan:** Woche 2 live schalten (nach Freigabe) → Signal messen → Woche 3 Sortiment auf bestperformende Nische ausbauen → Woche 4 Abo-/Mitgliedschafts-Pack + erster bezahlter Traffic-Test (Budget nur mit Freigabe).

**Demand-Validierung (vor Skalierung):** Shopify-Analytics (Impressions/Conversion) über 2 Wochen; Ziel = messbares Interesse, bevor Zeit/Budget skaliert wird.

**Erfolgskriterien (messbar):** erste Verkäufe > 0; Conversion-Rate der Listings; Wiederkehr-/Abo-Rate; CAC < Produktpreis sobald Ads laufen.

**Offene Freigaben, die ich brauche:** (a) Zielnische, (b) ob Higgsfield-Guthaben genutzt werden darf, (c) ob auf MeowUfo oder in neuem Store, (d) Veröffentlichungs-OK, (e) ob Plugin-Entschlackung (B.2 #6) durchgeführt werden soll.

---

### Gemeldete Blocker / nicht verfügbare Fähigkeiten [V]

- **mem0** Memory-Dienst: defekt (HTTP 401, Key nötig) — claude-mem ersetzt den Zweck.
- **Buchhaltung**: keine verifizierte Integration → extern/manuell.
- **~31 Connectoren** (Notion, Slack, Ahrefs, SimilarWeb, Salesforce …): Login via claude.ai-Connector-Einstellungen nötig, aus dieser Session nicht startbar.
- **omniroute / BigQuery / HubSpot / Asana / Discord / Terraform / Zoom**: Verbindung fehlgeschlagen.
- Exakte Token-Einsparungen: **nicht gemessen** (keine erfundenen Prozente).

_Ende des Berichts. Es wurde nichts gebaut, veröffentlicht, deployt, gekauft oder gelöscht; keine Secrets offengelegt._
