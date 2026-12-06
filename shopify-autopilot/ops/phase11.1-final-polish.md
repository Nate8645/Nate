# Phase 11.1 — Final Store Polish (Option B)

Stand 2026-12-06. **Nichts veröffentlicht. Live-Theme unverändert. Produkt bleibt DRAFT. Keine Ads/Bestellungen/Zahlungen/kostenpflichtige Dienste.**

Gearbeitet ausschließlich im **unveröffentlichten Theme „Kopie von Horizon", Theme-ID `211323715927`**.
Theme-Version nach dieser Phase: **`32aa800`**.

---

## 1. Professionelle Caelora-Navigation — LIVE (im Kopie-Theme)

Neues, globales Menü **`caelora-menu`** (`gid://shopify/Menu/338537644375`) erstellt und im Header-Block der Theme-Kopie verdrahtet (`sections/header-group.json` → Block `header-menu`, Setting `menu = "caelora-menu"`).

| Menüpunkt    | Ziel                                 |
| ------------ | ------------------------------------ |
| Startseite   | Startseite (Frontpage)               |
| MagGo        | Produktseite 10000 mAh MagGo (DRAFT) |
| Über Caelora | `/pages/ueber-caelora`               |
| FAQ          | `/pages/faq`                         |
| Kontakt      | `/pages/kontakt`                     |

**Wichtig / isoliert:** Ein neues Menü statt `main-menu` wurde bewusst gewählt. Shopify-Menüs sind global über alle Themes. Durch ein eigenes Menü, das **nur im Kopie-Theme** verlinkt ist, bleibt das Live-Theme unberührt.

Screenshot-Verifikation (Startseite): Navigation zeigt korrekt „Startseite · MagGo · Über Caelora · FAQ · Kontakt".

---

## 2. Premium-Footer — LIVE (im Kopie-Theme)

`sections/footer-group.json` angepasst:

- Newsletter-Überschrift „Join our email list" → **„Caelora"**
- Untertext „Get exclusive deals…" → **„Magnetische Wireless-Powerbanks für MagSafe-fähige iPhones."**
- Neuer Text-Block **Service & Info** mit Links:
  **Über Caelora · FAQ · Versand & Lieferung · Kontakt**
- Newsletter-Anmeldefeld (E-Mail) aus Horizon beibehalten.

Zusätzlich Footer-Menü **`caelora-footer`** (`gid://shopify/Menu/338537677143`) für spätere Verwendung angelegt (Über Caelora, FAQ, Versand & Lieferung, Kontakt).

**Keine erfundenen Firmenangaben:** Keine Adresse, keine Telefonnummer, keine USt-IdNr., keine Rechtstexte erfunden. Kontakt läuft über die Kontakt-Seite.

Screenshot-Verifikation: Footer zeigt „Caelora"-Block + „Service & Info"-Links + Newsletter-Feld.

---

## 3. Ankündigungsleiste — LIVE (im Kopie-Theme)

Announcement-Text auf **„Caelora – magnetische Wireless-Powerbanks für dein iPhone"** gesetzt
(`sections/header-group.json` → Announcement-Block). Screenshot bestätigt die Anzeige oben.

---

## 4. Generische Horizon-Texte „Mein Shop" — PARTIAL (Grenze dokumentiert)

- Im Theme änderbare generische Texte (Hero, Announcement, Footer-Newsletter) sind auf Caelora umgestellt.
- **„Mein Shop"** (Logo-Text im Header + Copyright „© 2026 Mein Shop" im Footer) ist der **globale Shop-Name** (Einstellungen → Store-Details), **nicht** im Theme editierbar. Eine Änderung hier würde auch den Live-Shop betreffen → **bewusst nicht geändert**.
- **Benötigte Nutzer-Aktion:** Shop-Name in Shopify Admin → Einstellungen → Store-Details von „Mein Shop" auf „Caelora" ändern (betrifft den gesamten Shop; daher Freigabe nötig).

---

## 5. Wiederverwendung bestehender Sections — erledigt

- Header-Group, Footer-Group und Hero stammen aus Horizon; nur Inhalte/Verknüpfungen angepasst, Architektur erhalten.
- Keine neuen Apps, keine kostenpflichtigen Dienste, keine fragilen neuen Block-Typen (Footer-Links als robuster Text-Block mit HTML-Links statt unbekanntem Menü-Block).

---

## Tests / QC

| Prüfung                                  | Ergebnis                                                                                                             |
| ---------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Theme-Commit (nicht publish)             | ✅ `32aa800`                                                                                                         |
| Navigation rendert (Desktop-Screenshot)  | ✅                                                                                                                   |
| Footer rendert inkl. Service-Links       | ✅                                                                                                                   |
| Announcement-Bar Caelora                 | ✅                                                                                                                   |
| Live-Theme unverändert                   | ✅ (eigenes Menü, nur Kopie verlinkt)                                                                                |
| Produkt DRAFT / nichts veröffentlicht    | ✅                                                                                                                   |
| Mobile-Screenshot bei echter Mobilbreite | ⚠️ Tool lieferte beide Male Desktop-Viewport (1440px); Inhalt ist über Horizons responsive CSS dennoch mobiltauglich |

---

## Vorschau

**Preview-Link (passwortgeschützt):**
`https://wp63jj-qa.myshopify.com/?preview_theme_id=211323715927`

Die PDP der Produktseite ist im Storefront **nicht** sichtbar, solange das Produkt DRAFT bleibt (Aktivieren = Veröffentlichen = verboten).

---

## Was noch fehlt (offene Punkte)

1. **Shop-Name „Caelora"** — globale Admin-Einstellung, Nutzer-Freigabe nötig (siehe §4).
2. **Produktseite live prüfen** — erst nach Freigabe zum Veröffentlichen des DRAFT-Produkts.
3. **Startseiten-Produktblock** zeigt aktuell Horizon-Platzhalter (T-Shirts, „CHF 19.99") — Featured-Collection auf die echte MagGo-Collection setzen (noch nicht beauftragt).
4. **Rechtstexte / Impressum / AGB** — bewusst nicht erfunden; müssen vom Betreiber eingesetzt werden.
5. **Versandkosten / Lieferzeiten** — weiterhin UNKNOWN bis verifizierte Daten vorliegen.

---

**Status Phase 11.1: LIVE im Kopie-Theme (Navigation, Footer, Announcement) · PARTIAL (globaler Shop-Name) · nichts veröffentlicht.** Arbeit gestoppt — warte auf nächste Freigabe.
