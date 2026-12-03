# Flow v0.1 — Architekturreview und Weiterentwicklung

**Review & Implementation Handover | 3. Dezember 2026**  
**Adressaten:** Project Owner und Claude Code  
**Basis:** „Flow Development Workflow“, HTML-Artifact v0.1 (Dezember 2026, Claude Code 2.1.x); begleitende Analyse durch ChatGPT.

## 0. Arbeitsauftrag an Claude

Der Project Owner stimmt den grundsätzlichen Empfehlungen dieses Reviews zu und möchte Flow entsprechend weiterentwickeln. Diese Zustimmung ist **keine Aufforderung zur unkritischen Übernahme** jeder Detailentscheidung. Dieses Dokument ist ein externes Architekturreview, keine verbindliche Implementierungsspezifikation.

**Dein Auftrag ist zunächst ein eigenständiges Review des Reviews.** Du sollst als verantwortlicher Engineering-Partner prüfen, ob die Empfehlungen fachlich richtig, in der aktuellen Claude-Code-Version umsetzbar, effizient und für Flow tatsächlich nützlich sind. Widersprich begründet, wenn du eine bessere Lösung siehst. Wenn du einer Empfehlung vollständig zustimmst, kannst du das ohne künstlich erzeugte Gegenargumente sagen.

1. Lies dieses Dokument vollständig und untersuche den tatsächlichen Stand des `agentic-workflow`-Repositories, insbesondere `docs/guide.md`, Skills, Agent-Definitionen, Hooks, Plugin-Manifest, Projektprofil und Permission-Templates. Behandle das Repository als aktuelle Source of Truth; markiere Abweichungen zwischen Artifact, Review und Implementierung.
2. Verifiziere versionsabhängige Aussagen anhand der aktuellen offiziellen Claude-Code-Dokumentation und der tatsächlich verwendeten Runtime. Unterscheide belegte Fakten, Annahmen und Empfehlungen. Führe ungefährliche Tests in einer isolierten Testumgebung durch, wenn dies zur Klärung erforderlich ist.
3. Bewerte R1–R8 unabhängig. Gib pro Empfehlung ein Urteil: **Accept / Accept with changes / Reject / Defer / Already implemented**, Begründung, erwarteten Nutzen, Aufwand, Risiken sowie betroffene Dateien oder Komponenten. Prüfe auch die Zielarchitektur und die vorgeschlagenen Nicht-Ziele.
4. Hinterfrage insbesondere Overengineering, doppelte native Claude-Code-Funktionalität, zusätzlichen Tokenverbrauch und menschlichen Koordinationsaufwand. Priorisiere die kleinste robuste Lösung. Erstelle keine zusätzlichen Agenten, Skills, Services oder Konfigurationsfelder ohne erkennbaren Nutzen.
5. Stelle dem Owner nur notwendige Rückfragen, deren Antworten die Architektur, Sicherheit, Anforderungen oder Priorisierung wesentlich verändern. Recherchiere Fakten selbst. Kennzeichne Fragen als blocking, deferred oder delegated; schlage sinnvolle Defaults vor, sofern eine Entscheidung reversibel ist.
6. Lege dem Owner deine konsolidierte Einschätzung und einen priorisierten, in kleine überprüfbare Slices gegliederten Umsetzungsplan vor. Warte vor wesentlichen Implementierungsänderungen auf die Freigabe. Danach setze die genehmigten Änderungen inkrementell um und prüfe sie mit Tests bzw. Evals. Halte die bestehenden Human Gates und Sicherheitsgrenzen ein; keine eigenmächtigen Commits, Pushes, Merges oder Deployments entgegen der Projektregeln.
7. Aktualisiere die maßgebliche Dokumentation und ggf. das daraus gerenderte Artifact, ohne redundante Source-of-Truth-Dateien zu schaffen. Berichte am Ende, welche Empfehlungen umgesetzt, geändert, zurückgestellt oder verworfen wurden und warum. Nenne tatsächliche Testergebnisse, offene Risiken und fehlende Nachweise ausdrücklich.

**Erwarteter erster Output:** eine kurze Gesamtbeurteilung, eine Entscheidungstabelle zu R1–R8, notwendige Rückfragen (nur falls relevant) und ein realistischer, priorisierter Implementierungsplan. Keine Implementierung als Ersatz für das Review.

## 1. Executive Summary

Flow ist ein sehr durchdachter, moderner *Human-led Agentic Software Engineering Workflow*. Er ist bewusst kein komplexes Multi-Agent-Framework: Claude Code übernimmt Architekturarbeit, Implementierung und Reviews; der Owner behält die Kontrolle über relevante Entscheidungen. Ein zentrales Plugin kapselt den Prozess, während kleine Projektprofile die lokale Anpassung ermöglichen.

**Konzeptionelle Gesamtbewertung: 8,5 / 10.** Der Ansatz ist für einen hands-on Entwickler und technischen Projektleiter besonders passend, weil er die eigenen Fähigkeiten skaliert statt die Person aus dem Entwicklungsprozess zu entfernen. Die wesentlichen Stärken sind die Separation of Concerns, die frischen Review-Kontexte, der Bounded Grill, die fünf Human Gates und das versionierbare Projektwissen.

Die wichtigsten Verbesserungen betreffen risikoadaptive Prozesstiefe, tatsächliche technische Durchsetzung der Schutzmechanismen, Acceptance Criteria mit verifizierbarer Evidence, persistente Slice-Zustände und messbare Effizienz. Das Ziel ist nicht mehr Agentic Complexity, sondern bessere Software mit weniger menschlichem Koordinationsaufwand.

**Review-Grenzen:** Bewertet wurde das vollständige Konzept-Artifact, nicht der ausführbare Plugin-Quellcode. Die Bewertung ist qualitativ, nicht benchmarkbasiert. Technische Eigenschaften der Runtime müssen gegen die installierte Version, Konfiguration und tatsächliche Tests geprüft werden. Keine der Empfehlungen ist ein bereits nachgewiesenes Testergebnis.

### 1.1 Bewertungsmatrix

| Dimension | Bewertung | Einordnung |
|---|---:|---|
| Architektur & Separation of Concerns | 9,5/10 | Klare Abgrenzung der Mechanismen |
| Human-in-the-Loop | 9,5/10 | Explizite Entscheidungspunkte |
| Context Engineering | 9/10 | Selektiver Kontext, Fresh Reviews |
| Wiederverwendbarkeit | 9,5/10 | Zentrales Plugin, kleine Profile |
| Qualitätssicherung | 8/10 | Tests und Reviews, Evidence ergänzen |
| Lernfähigkeit des Systems | 8,5/10 | Repository-Memory und Retro |
| Effizienz & Tokenverbrauch | 7,5/10 | Starre Prozesskosten reduzieren |
| Technische Durchsetzbarkeit | 7,5/10 | Schutzmechanismen verifizieren |
| Robustheit & Wiederaufnahme | 7/10 | Expliziten Execution State ergänzen |
| Developer Experience | 9/10 | Drei klare Commands, wenig Orchestrierung |

Die Gesamtnote ist eine eigenständige qualitative Einschätzung, kein gewichteter oder gemessener Durchschnitt.

## 2. Ist-Zustand und Stärken

### 2.1 Prozess und Verantwortlichkeiten

Flow v0.1 verwendet die drei zentralen Commands `/flow:architect`, `/flow:build-slice` und `/flow:review-slice`. `/flow:init` richtet das Projekt einmalig ein. Der Architect entwickelt im Hauptkontext gemeinsam mit dem Owner ein Feature-Design mit Decision Log und vertikalen Slices. Der Builder plant im Plan Mode, implementiert testorientiert auf einem Branch und führt lokale Checks aus. Im Review beurteilen spezialisierte Subagents die Ergebnisse, bevor der Hauptagent Findings triagiert und Änderungen vorschlägt. CI prüft die Änderung vor dem Merge. Der Owner behält Merge und Deployment selbst in der Hand.

| Human Gate | Entscheidung | Vorgesehene Durchsetzung in v0.1 |
|---|---|---|
| G1 Design | Was, warum, welche Slices | Skill stoppt und fragt; Designstatus approved |
| G2 Plan | Wie wird der Slice umgesetzt? | Native Plan-Mode-Freigabe |
| G3 Commit / PR | Commit, Push, PR | Permission-Regeln: ask |
| G4 Merge | Merge nach main | Permission-Regeln: deny; Branch Protection |
| G5 Deploy | Deployment, Cloud-Änderungen | Permission-Regeln: deny; manuelle Aktion |

Die fünf Gates sind eine gute Governance-Grundlage. Die technische Reichweite der Regeln muss allerdings separat geprüft werden (R2).

### 2.2 Trennung von Prozess und Projektwissen

Die stärkste strukturelle Entscheidung ist ein versioniertes Flow-Plugin, das den generischen Entwicklungsprozess enthält. Projekte ergänzen lediglich ihre spezifischen Fakten und Regeln. Dadurch wird vermieden, dass jede Codebase ihren eigenen kopierten Workflow pflegen muss.

| Building Block | Verantwortung |
|---|---|
| Skills | Wiederverwendbarer Ablauf: architect, build-slice, review-slice, init |
| Subagents | Spezialisierte, frische Review-Kontexte; Explore für Recherche |
| Hooks | Laufzeitprüfungen, Formatierung, Lint, geschützte Dateien |
| Permissions | Freigaben und Zugriffsgrenzen |
| `.claude/flow.json` | Sprache, Pfade, Checks, Grill-Budget, Review-Fokus, Schutzpfade |
| `.claude/settings.json` | Projektbezogene Claude-Code-Konfiguration und Permission-Regeln |
| `CLAUDE.md` | Dauerhaft relevante Konventionen, Befehle und Domain-Regeln |
| Repository-Dokumentation | Designs, ADRs, Glossar, Entscheidungen und später Slice-State |
| MCP | Zugriff auf externe Systeme, wenn tatsächlich erforderlich |

Die Regel, zunächst einen Profile Key oder eine CLAUDE.md-Ergänzung zu versuchen, bevor Skills geforkt werden, ist sinnvoll. Sie sollte nicht dazu führen, dass das Profil zu einer zweiten Programmiersprache wird. Native Claude-Code-Features haben Vorrang vor eigenen Nachbauten.

### 2.3 Fresh Context für Reviewer

Ein Agent, der seine eigene Implementierung im selben Kontext prüft, kann seine ursprünglichen Annahmen reproduzieren. Fresh-context Reviewer reduzieren dieses Anchoring-Risiko. Die Trennung von Builder und Evaluator ist daher sinnvoll und entspricht verbreiteten Agent-Harness-Patterns [1–3].

Frischer Kontext garantiert allerdings weder Fehlerfreiheit noch statistische Unabhängigkeit. Dasselbe Modell kann dieselben systematischen Fehler machen. Die optionale Second-Model-Review (z. B. Codex oder Gemini CLI) ist deshalb für kritische Slices interessant, aber nicht pauschal notwendig. Reviewer brauchen die fachliche Spezifikation und die relevanten Repo-Fakten, nicht die Entstehungskonversation (R4).

### 2.4 Bounded Grill und Decision Ownership

Der innovativste Teil von Flow ist die Weiterentwicklung von Matt Pococks `grill-with-docs`. Ein AI-Interview kann lange dauern und trotzdem nur zu einer Reihe von Zustimmungen führen. Flow begrenzt die Interviewtiefe und macht sichtbar, welche Entscheidungen tatsächlich vom Owner getroffen wurden.

| Entscheidungstyp | Flow-Verhalten |
|---|---|
| Fact | Selbst in Code und Dokumentation recherchieren |
| What / Why | Offene Frage ohne vorweggenommene AI-Empfehlung |
| How | Empfehlung, stärkstes Gegenargument, Confidence, Revisionsbedingungen |
| Bare yes | Als accepted recommendation festhalten |
| Irreversible Entscheidung | Eigene Begründung des Owners erforderlich |
| Riskanteste akzeptierte Empfehlung | Frischer Architecture Reviewer hinterfragt sie vor G1 |

Das Budget von maximal fünf Fragen pro Runde und zwei Runden (vier für High-Risk-Themen) schützt die Zeit des Owners. Die Decision Tree-Logik berücksichtigt nur aktuell entscheidbare Fragen. Glossar und Edge-Case-Szenarien stützen ein gemeinsames Domain-Verständnis. Der Decision Log adressiert Automation Bias, ohne jede Zustimmung künstlich zu einer Diskussion zu machen. Die Verbesserung in R5 stellt sicher, dass kritische Fragen nicht durch das Budget verlorengehen.

### 2.5 Repository as Memory, ADRs und Thin Vertical Slices

Designs, Entscheidungen, Glossar und Konventionen gehören in versionierbare Dateien statt ausschließlich in Chat-Histories. Sie bleiben bei Sessionwechsel, Modellwechsel oder einem späteren Toolwechsel verfügbar. ADRs nur für tatsächlich schwer reversible, überraschende Entscheidungen mit relevanten Trade-offs vorzusehen, verhindert Dokumentationsinflation.

Thin Vertical Slices machen Fortschritt, Reviews und Fehlerbegrenzung handhabbar. Die Slices sollten tatsächlich überprüfbare fachliche Ergebnisse liefern und nicht lediglich technische Schichten abarbeiten. Der bestehende Retro-Ansatz, wiederholte Fehler durch konkrete Anpassungen an Profil, CLAUDE.md, Hooks oder Agenten zu beheben, bildet eine gute Basis für Continuous Improvement.

## 3. Einordnung: State of the Art

**Architekturphilosophie: ja. Nachgewiesene Leistungsfähigkeit: noch offen.** Flow greift zentrale moderne Agentic-Engineering-Patterns auf, ohne eine unnötig komplexe eigene Orchestrierung aufzubauen. Anthropics Veröffentlichungen über Agent Harnesses, inkrementelle Implementierung und getrennte Evaluatoren stützen diese Richtung [1–4].

| Best Practice | Stand in Flow v0.1 |
|---|---|
| Agent Harness statt reinem Prompt Engineering | Vorhanden |
| Context Isolation | Vorhanden |
| Structured Artifact Handover | Vorhanden |
| Human-in-the-Loop | Vorhanden |
| Progressive Skill Loading | Durch Skills konzeptionell vorgesehen |
| Evaluator-Optimizer Pattern | Vorhanden |
| Model Routing | Reviewer-Rollen mit Opus / Sonnet; Wirksamkeit offen |
| Least Privilege | Teilweise; externe Grenzen prüfen |
| Risk-based Orchestration | Teilweise; Security Review bereits selektiv |
| Persistent Execution State | Ausbaufähig |
| Requirement-based Verification | Ausbaufähig |
| Agent Observability & Evals | Im Artifact nicht explizit beschrieben |

Eine moderne Architektur ist kein Selbstzweck. Flow muss zeigen, dass zusätzliche Schritte tatsächlich Defekte und Rework reduzieren oder menschliche Zeit sparen. Ein simpler Workflow mit guten Tests kann einem komplizierten Agenten-Setup überlegen sein.

## 4. Empfehlungen für Flow v0.2

### R1 — Adaptive Workflow-Tiefe statt starrer Prozesskosten

**Priorität P1 | Hoher erwarteter Effizienzgewinn**

Der volle Flow ist für größere Features geeignet, aber nicht für jede Textkorrektur, jeden einfachen Bugfix oder triviales Refactoring. Ein fester Architect, Design Reviewer, Plan Approval und mehrere Implementierungsreviews pro Änderung können die Koordination verteuern und den Owner zu routinemäßigem Abnicken verleiten.

| Modus | Einsatz | Vorgeschlagener Ablauf |
|---|---|---|
| Fast | Lokale, leicht reversible Bugfixes, kleine Änderungen | Build → relevante Checks → Approval; schlanker Review nach Bedarf |
| Standard | Normale Features | Bestehender Flow: Design → Plan → Build → Review → CI |
| Critical | Auth, Secrets, Datenmigration, zentrale Architektur, irreversible Änderungen | Voller Flow, tieferes Design, gezielte zusätzliche Reviewer, stärkere Verification |

Fast / Standard / Critical sind vorgeschlagene Ausführungsmodi, nicht drei neue Plugins. Ein Parameter, ein sinnvoller Default oder eine kleine Auswahl im bestehenden Skill kann ausreichen. Claude schlägt die Einstufung vor; der Owner bestätigt relevante Entscheidungen. Ein sicherheitskritischer oder irreversibler Slice darf nicht autonom in Fast herabgestuft werden. Eine Eskalation muss möglich sein, wenn sich während der Arbeit das Risiko erhöht. Unklare Änderungen erhalten konservativ den Standard- oder Critical-Modus.

Commit-, Merge-, Deployment- und sonstige harte Schutzgrenzen bleiben unabhängig vom Modus erhalten. Kein Fast-Modus darf Berechtigungen umgehen. G1 und G2 können bei kleinen Änderungen nach einer vom Owner freigegebenen Prozessregel vereinfacht werden, statt pauschal jeden Plan freizugeben. Architektur- und Security-Reviewer werden abhängig von Scope und Risiko ausgewählt; ein zusätzlicher Reviewer muss einen klaren Zweck haben.

**Vorgeschlagene Abnahme:** Ein kleiner Bugfix durchläuft nachweislich weniger Schritte als ein normales Feature. Ein Security-Slice bleibt im geeigneten Modus. Die Schutzgrenzen gelten in allen Modi. Keine neuen Agenten oder duplizierten Skills nur für die Modusauswahl.

### R2 — Technische Garantien präzisieren und tatsächlich durchsetzen

**Priorität P0 | Sicherheit und Verlässlichkeit**

Das Artifact formuliert die Durchsetzung von Hooks und Permission-Regeln sehr absolut. Diese Aussage sollte eingeschränkt werden. Claude-Code-Permissions, Hooks und Sandbox-Regeln bieten wichtige Laufzeitkontrollen, sind aber keine universellen Sicherheitsgarantien unabhängig von allen Konfigurationen, Tools und Ausführungswegen [5–8].

Bash-Regeln erkennen bestimmte Aufrufe; sie decken nicht automatisch jede alternative Ausführungsmöglichkeit über Skripte oder andere Tools ab. Read/Edit-Regeln sind keine allgemeine OS-Dateisystemgrenze. Fehler oder Timeouts von Hooks können abhängig von Event, Version und Fehlerkonfiguration nicht blockierend sein. Die Hooks-Referenz beschreibt `onFailure: "block"` für unterstützte Konfigurationen; Claude soll die Unterstützung und genaue Semantik in der installierten Version verifizieren. Settings-Präzedenz, Permission Mode, Sandbox-Ausnahmen, MCP-Zugriff und verfügbare Credentials beeinflussen das tatsächliche Schutzlevel.

| Schutzebene | Mechanismen | Zweck |
|---|---|---|
| 1 — Behavioral Guidance | CLAUDE.md, Skills, Prompts | Gewünschtes Modellverhalten |
| 2 — Runtime Enforcement | Hooks, Permissions, Sandbox | Kontrollierte Aktionen in der Agent-Umgebung |
| 3 — External Enforcement | GitHub Rulesets, CI, IAM, Credential Isolation | Grenzen der Agent-Identität außerhalb der Runtime |

Wenn Claude niemals in Production deployen darf, sollte seine Ausführungsidentität nach Möglichkeit gar keine Production-Deployment-Credentials besitzen. GitHub Branch Protection und erforderliche CI-Checks sind gute externe Schutzebenen; wirksame Regeln und Rollen sind separat zu prüfen. Schütze auch die eigenen Policy-Dateien und Hook-Skripte vor unbeabsichtigter Modifikation. Sicherheitsrelevante Hooks müssen bei Ausfall sicher reagieren, soweit die Runtime dies unterstützt; reine Qualitätschecks dürfen abhängig vom Fehlerfall kontrolliert abbrechen und einen Blocker melden.

Die bestehenden `/flow:init`-Smoke-Tests (Secret-Datei, Lint-Fehler, Type-Fehler, verbotener Merge) sollten beibehalten und ergänzt werden: Hook-Fehler, fehlende Tools, relevante Permission Modes und alternative freigegebene Toolpfade in einer isolierten Testumgebung. Teste mit Dummy-Secrets und ungefährlichen lokalen Ressourcen, nicht gegen echte Production-Systeme. Dokumentiere klar, was technisch verhindert wird, was nur ein Prompt auslöst und was lediglich eine Prozessregel ist.

**Vorgeschlagene Abnahme:** Nachvollziehbare Schutzmatrix je Gate mit Mechanismus, Grenzen und Testnachweis; kritische externe Aktionen sind durch geeignete Identitäts-/Serverregeln abgesichert oder explizit als Restrisiko ausgewiesen. Kein unqualifiziertes Versprechen, das sich nicht belegen lässt.

### R3 — Acceptance Criteria und Evidence-Based Verification

**Priorität P0 | Qualität und fachliche Korrektheit**

Test-first Development, grüne Checks und gute Code Reviews reichen nicht automatisch aus, wenn die Anforderung falsch verstanden wurde. Ein Agent kann Tests für eine falsche Implementierung schreiben. Deshalb sollte jeder Slice schon im genehmigten Feature-Design überprüfbare Acceptance Criteria erhalten. Reviewer prüfen nicht nur den Diff, sondern auch, ob die fachlichen Kriterien erfüllt und die Nachweise belastbar sind.

**Traceability:** Requirement → Acceptance Criterion → Implementation → Test → Evidence.

Beispiel für einen Password-Reset-Slice (rein illustrativ):

| Criterion | Evidence | Status |
|---|---|---|
| AC-01: Reset anfordern | Integrationstest | Bestanden |
| AC-02: Token nur einmal nutzbar | Security-Test | Bestanden |
| AC-03: Token läuft nach 15 Minuten ab | Automatisierter Zeittest | Bestanden |
| AC-04: Reset funktioniert im UI | End-to-End-Test | Ausstehend |

Der Slice ist im Beispiel noch nicht vollständig verifiziert. Fehlende, nicht ausführbare oder übersprungene Tests dürfen nicht als bestanden dargestellt werden. Kritische Acceptance Criteria erfordern vor Freigabe einen Nachweis oder eine explizite Entscheidung des Owners. Review-Fixes müssen relevante Checks erneut durchlaufen; Evidence muss zum tatsächlich geprüften Stand passen.

Bei UE5-Blueprint-Projekten können manuelle Gameplay-Tests, Editor-Testszenarien und reproduzierbare Beobachtungen sinnvolle Evidence sein. Die Art der Verification soll das Projektprofil berücksichtigen, nicht blind die Möglichkeiten einer klassischen textbasierten Codebase voraussetzen.

**Vorgeschlagene Abnahme:** Ein Slice-Template enthält überprüfbare Kriterien mit eindeutigen IDs und Nachweisen. Der Reviewer erkennt absichtlich fehlende Evidence. Ein nicht verifizierter Slice wird nicht als erfolgreich abgeschlossen ausgegeben. Kein unnötiges separates Test-Management-System.

### R4 — Fresh Sessions gezielt statt dogmatisch einsetzen

**Priorität P2 | Context Engineering und Token-Effizienz**

Fresh Sessions können Ballast und Anchoring vermeiden. Allerdings ist aktueller Arbeitskontext für lokale iterative Änderungen oder Review-Fixes wertvoll. Ihn stets zu verwerfen verursacht erneut Repository-Recherche und Tokenverbrauch.

| Übergang | Empfehlung |
|---|---|
| Architect → Builder | Fresh Session mit genehmigtem Design |
| Builder → Reviewer | Fresh Subagent mit relevantem Review-Paket |
| Reviewer → Bugfix | Bestehende Builder-Session, sofern verfügbar und sinnvoll |
| Slice A → Slice B | Fresh Session mit persistentem Handover |
| Kleine iterative Änderungen | Bestehende Session, wenn Kontext noch brauchbar ist |

Reviewer erhalten das genehmigte Design, Acceptance Criteria, relevante ADRs, Diff und lesenden Zugriff auf relevante Repository-Bereiche. Sie sollen nicht die Entstehungskonversation, Selbstbewertungen oder Rechtfertigungen des Builders übernehmen. Read-only Tool-Zugriff muss tatsächlich geprüft werden [9]. Unabhängig bedeutet nicht uninformiert. Die Auswahl des Modells und optionaler Second-Model-Reviews soll risikobasiert erfolgen; Opus/Sonnet-Zuweisungen sind sinnvolle Startannahmen, keine dauerhaft optimalen Garantien.

**Vorgeschlagene Abnahme:** Ein Reviewer kann in einer frischen Session den fachlichen Scope, die Kriterien und den relevanten Code nachvollziehen. Kleine Review-Fixes erfordern nicht zwingend eine komplett neue Implementierungssession. Bei fehlendem oder erschöpftem Kontext bleibt die Wiederaufnahme über Dateien möglich.

### R5 — Bounded Grill: offene Entscheidungen und Entscheidungsqualität

**Priorität P2 | Weniger Rückfragen, bessere Entscheidungen**

Behalte das Question/Round Budget, aber unterscheide offene Entscheidungen explizit:

| Kategorie | Konsequenz |
|---|---|
| Blocking | Design darf nicht als vollständig genehmigt gelten, solange die Entscheidung offen ist |
| Deferred | Bewusst in einen späteren Slice verschoben; Abhängigkeit und Zeitpunkt dokumentieren |
| Delegated | Claude darf innerhalb genehmigter Grenzen selbst entscheiden |

Eine Budgetgrenze ist kein Grund, eine entscheidende Architekturfrage zu übergehen. Falls Blocking Questions verbleiben, eskaliert der Architect gezielt an den Owner, statt weitere breite Fragerunden zu beginnen. Delegierte Entscheidungen brauchen nicht alle einen ADR oder ausführliche Begründung.

Selbstberichtete LLM-Confidence ist keine zuverlässig kalibrierte Wahrscheinlichkeit. Ergänze oder ersetze die Confidence-Angabe durch Evidence, Assumptions, Cost of being wrong, Reversibility und What would change my mind. Gerade schwer reversible und teure Fehlentscheidungen verdienen mehr Aufmerksamkeit. Behalte die Unterscheidung owner / accepted recommendation und den unabhängigen Critic bei, aber gewichte den Aufwand nach Risiko und nicht nach Anzahl der Zustimmungen. Kein künstlicher Widerspruch, wenn der Reviewer keine substanzielle Gegenposition findet.

**Vorgeschlagene Abnahme:** Ein Design mit ungeklärter Blocking Question wird nicht als abgeschlossen ausgegeben. Reversible Details können delegiert werden. Der Review des Decision Logs benennt nachvollziehbare Risiken statt pauschaler Confidence-Werte oder unnötiger Gegenargumente.

### R6 — Persistenter Slice-State und zuverlässige Wiederaufnahme

**Priorität P1 | Robustheit und Kontinuität**

Das bestehende Feature-Design ist bereits ein Handover. Ergänze den aktuellen Bearbeitungszustand und die nächste Aktion in einer eindeutigen, möglichst kleinen Struktur innerhalb der bestehenden Dokumentation. Keine zusätzliche Datenbank, kein Orchestrator-Service, kein allgemeines Agent-Memory-Framework.

Beispiel (illustrativ; die Slices sind hier nur Platzhalter):

| Feature FEAT-012 | Status |
|---|---|
| Slice A — Data Model | Merged |
| Slice B — API | Merged |
| Slice C — Frontend | In Review |
| Slice D — Permissions | Pending |

Current branch: `feature/user-management-c`. Next action: Review Finding R-03 beheben, relevante Tests erneut ausführen. Weitere sinnvolle Informationen: genehmigte Designrevision, offene Blocker, Nachweisstatus und ggf. relevanter Commit. Ein expliziter `blocked`-Status verhindert, dass Probleme fälschlich als erfolgreiche Abschlüsse erscheinen.

G1-Freigaben sollen an eine bestimmte Designrevision gebunden sein. Wesentliche Scope- oder Architekturänderungen erfordern eine erneute Freigabe. Beim Wiederaufnehmen muss Claude gespeicherten State gegen den tatsächlichen Branch, die Repository-Historie und ggf. CI/PR-Status prüfen; der State darf nicht als ungeprüft wahr behandelt werden. Halte Dokumentation und tatsächlichen Git-Zustand konsistent.

**Vorgeschlagene Abnahme:** Eine neue Session setzt einen unterbrochenen Slice mit korrektem Kontext und nächstem Schritt fort. Eine veraltete oder widersprüchliche Zustandsangabe wird erkannt. Wesentliche Änderungen an einem genehmigten Design benötigen erneut G1. Der State ist ohne zusätzliche Infrastruktur nutzbar.

### R7 — Hooks effizienter und fehlertoleranter gestalten

**Priorität P1 | Laufzeit und Robustheit**

Formatierung und Linting nach jedem Edit können insbesondere in großen Projekten den Durchsatz reduzieren. Ein Stop Hook, der bei fehlgeschlagenem Typecheck immer wieder blockiert, kann bei bereits existierenden Fehlern, fehlenden Dependencies oder Tool-Ausfällen eine nicht auflösbare Schleife erzeugen. Die Claude-Code-Hooks-Referenz beschreibt Stop-Hook-Mechanismen und die Behandlung von Hook-Fehlern [5].

| Zeitpunkt | Vorgeschlagene Checks |
|---|---|
| Vor jeder relevanten Änderung | Protected Files, Berechtigungsprüfung |
| Nach einem Edit | Schnelle lokale Formatierung, ggf. sehr günstige Checks |
| Nach einem logischen Arbeitsschritt | Relevantes Linting und fokussierte Tests |
| Vor Review / Abschluss | Vollständiger projektbezogener Typecheck, Tests, Build |
| Vor Merge | Unabhängige CI-Prüfungen |

Die konkrete Frequenz soll vom Projektprofil und gemessenen Laufzeiten abhängen. Vorhandene Fehler sollten als Baseline erkannt und separat behandelt werden, statt endlose Reparaturversuche auszulösen. Unlösbare Fehler müssen einen expliziten `blocked`-Status ermöglichen. Definiere begrenzte Wiederholungen und überprüfe, wie sich Stop Hooks bei erneutem Stop und bei Timeouts verhalten. Ein kontrollierter Abbruch darf niemals als erfolgreicher Slice-Abschluss gelten. Sicherheitskontrollen müssen unabhängig von dieser Optimierung wirksam bleiben.

**Vorgeschlagene Abnahme:** Kein endloser Stop-Loop bei absichtlich fehlender Dependency oder pre-existing Fehlern. Schnelle lokale Checks funktionieren weiterhin; vollständige Checks finden vor Review und Merge statt. Eine fehlende Prüfgrundlage bleibt als Blocker sichtbar.

### R8 — Flow selbst evaluieren und messbar verbessern

**Priorität P2 | Kontinuierliche Verbesserung**

Das Retro-Konzept ist bereits sinnvoll. Ergänze es durch wenige aussagekräftige Metriken und, wo praktikabel, automatisierte Plugin-Evals. Claude Code stellt hierfür eigene Plugin-Eval-Funktionalität bereit [10]; Anthropics Eval-Methodik liefert weitere Anregungen [4].

| Metrik | Aussage |
|---|---|
| Human Active Time | Aktive Zeit des Owners inkl. Freigaben, Rückfragen und Debugging |
| Lead Time per Slice | Gesamtdauer vom Beginn bis zur definierten Abnahme |
| Token Usage | Aufwand der Modellaufrufe, ggf. Kosten |
| Actionable Review Findings | Verifizierte, nützliche Findings statt bloßer Finding-Anzahl |
| Rework Rate | Anteil der Slices mit ungeplanter Nacharbeit |
| Escaped Defects | Fehler, die trotz Workflow in Main gelangen |

Human Active Time ist besonders wichtig. Ein zusätzlicher Reviewer kann sich lohnen, wenn er mehr Tokens kostet, aber erhebliche menschliche Debugging-Zeit spart. Umgekehrt sind Reviews mit vielen irrelevanten Findings ein Signal für Anpassung oder Entfernung. Definiere die Messgrößen einfach, konsistent und vergleichbar; vermische nicht ungleich komplexe Slices. Wo Tokenmessung nicht verfügbar ist, markiere sie als fehlend statt zu schätzen.

Starte mit fünf bis zehn realen Features oder repräsentativen Aufgaben in einem Projekt ohne kritische Production-Zugriffe. Halte die Metriken zunächst leichtgewichtig fest. Ergänze einige wiederholbare Eval Cases für die Kernfunktionen (z. B. Fast/Standard/Critical-Routing, Blocking Question, Review ohne Evidence, unterbrochener Slice). Vergleiche bei Bedarf gegen eine einfachere Baseline bzw. einen Workflow ohne Plugin. Baue keine umfangreiche Observability-Plattform, bevor die Daten einen konkreten Bedarf zeigen.

**Vorgeschlagene Abnahme:** Eine kleine, wiederholbare Eval-Suite oder dokumentierte Testfälle existieren; das Team kann Nutzen und Prozesskosten anhand echter Daten diskutieren. Retros führen zu gezielten Anpassungen statt reflexhafter Erweiterung des Workflows.

## 5. Empfohlene Zielarchitektur

Die bestehenden drei Commands bleiben erhalten. Es gibt keinen zusätzlichen Orchestrator. Der Owner wählt bzw. bestätigt die risikoadaptive Prozesstiefe. Das Plugin nutzt die vorhandenen Claude-Code-Mechanismen und persistente Dateien.

| Phase | Zielbild |
|---|---|
| Intake | Owner definiert Ziel; Claude schlägt Fast / Standard / Critical vor |
| Architect | Bounded Grill, priorisierte Entscheidungen, Design, Thin Vertical Slices, Acceptance Criteria; Architecture Critic risikobasiert |
| G1 | Owner genehmigt konkrete Designrevision |
| Build-slice | Plan Mode / G2 nach Modus; Implementierung, Tests und schnelle Hooks; Zustand aktualisieren |
| Review-slice | Fresh-context Reviewer mit Design, Diff, Criteria und Evidence; Triage: fix / reject / ask |
| G3 | Owner genehmigt Commit, Push, PR nach geltender Policy |
| CI | Unabhängige Qualitätschecks |
| G4 / G5 | Owner kontrolliert Merge und Deploy; externe Schutzebenen |
| Querschnitt | Repository as Memory, Slice State, Test Evidence, Retro, Metriken / Evals |

Fast vereinfacht ausgewählte Phasen, nicht die kritischen Berechtigungsgrenzen. Architecture- und Security-Reviews richten sich nach Scope und Risiko; Second-Model-Reviews bleiben optional. Standard ist die Weiterentwicklung des bisherigen Ablaufs. Critical erweitert ihn nur dort, wo die Kosten eines Fehlers das rechtfertigen.

## 6. Bewusste Nicht-Ziele

Folgende Mechanismen sind technisch interessant, für Flow aber derzeit nicht als Standard erforderlich:

- Permanente Agent Teams mit gegenseitiger Kommunikation oder zusätzlicher Manager-/Supervisor-Agent.
- Eigener Vector Store, komplexes Agent-Memory-Framework oder zusätzliche Workflow Execution Engine.
- Verpflichtende Multi-Model-Reviews für jede kleine Änderung.
- Umfangreiches Issue-Management für kleine Features oder allgemeine Observability-Plattform.

Die im Artifact genannten optionalen Erweiterungen (Wayfinder für größere Epics, GitHub Action für PR-Reviews, Worktrees für unabhängige Slices, Dynamic Workflows für große Fan-outs) bleiben Optionen bei nachgewiesenem Bedarf. Flow soll nicht selbst zu einem Großprojekt werden, das vom eigentlichen Entwickeln abhält.

## 7. Roadmap und Priorisierung

| Prio | ID | Backlog Item |
|---|---|---|
| P0 | R2 | Technische Garantien präzisieren und testen |
| P0 | R3 | Acceptance Criteria und Test Evidence pro Slice |
| P1 | R1 | Fast / Standard / Critical einführen |
| P1 | R6 | Persistenten Slice-State ergänzen |
| P1 | R7 | Hook-Frequenz und Stop-Hook-Logik optimieren |
| P2 | R5 | Blocking / Deferred / Delegated Decisions |
| P2 | R4 | Fresh Sessions gezielter einsetzen |
| P2 | R8 | Metriken und Plugin Evals ergänzen |

P0 bedeutet, dass die Schutz- und Verifikationsgrundlage zuerst klar und belastbar sein sollte. P1 adressiert Effizienz und Robustheit des täglichen Einsatzes. P2 verfeinert die Entscheidungs-, Kontext- und Evaluationsmechanismen. Eine minimale Baseline-Messung kann bereits vor den Änderungen sinnvoll sein, auch wenn umfassendere Evals später folgen.

Diese Reihenfolge ist ein Vorschlag. Claude soll Abhängigkeiten und Implementierungsstand prüfen und die Reihenfolge begründet anpassen. Genehmigte Änderungen sollten in kleinen Slices mit klarer Abnahme umgesetzt werden. Nicht alle Verbesserungen müssen gleichzeitig implementiert werden. Bereits vorhandene Funktionalität wird nicht dupliziert.

## 8. Schlussfolgerung

| Beibehalten | Weiterentwickeln |
|---|---|
| Drei zentrale Commands | Adaptive Prozesstiefe |
| Bounded Grill | Entscheidungspriorisierung und Evidence |
| Fünf Human Gates | Nachgewiesene technische Durchsetzung |
| Zentrales Plugin | Messbare Plugin-Qualität |
| Repository as Memory | Persistenter Execution State |
| Fresh-context Reviewer | Acceptance-based Verification |
| Thin Vertical Slices | Risikobasierte Reviewer-Auswahl |

Flow v0.1 ist eine sehr gute Ausgangsbasis und kann nach einer Prüfung der tatsächlichen Schutzgrenzen in einem risikoarmen Projekt praktisch erprobt werden. Ein grundlegender Redesign ist nicht erforderlich. Der nächste sinnvolle Schritt ist ein unabhängiges Review durch Claude anhand des tatsächlichen Repositories, anschließend die priorisierte Weiterentwicklung und empirische Erprobung.

Der beste Agentic AI Workflow ist nicht der mit den meisten modernen Mechanismen, sondern der, mit dem nachhaltig die beste Software mit dem geringsten eigenen Koordinationsaufwand entsteht.

## 9. Referenzen und Verifikationsgrundlage

**Primärquelle:** „Flow Development Workflow.html“, Artifact v0.1, Dezember 2026. Das Artifact verweist auf `docs/guide.md` im `agentic-workflow`-Repository als Source of Truth. Dieses Repository wurde im externen Review nicht geprüft.

Die folgenden offiziellen Quellen wurden zur Einordnung bzw. technischen Gegenprüfung am 3. Dezember 2026 herangezogen. Sie sind lebende Dokumentation; Claude soll konkrete Aussagen gegen die installierte Version und die wirksame Konfiguration verifizieren.

[1] Anthropic — Building effective agents: https://www.anthropic.com/engineering/building-effective-agents  
[2] Anthropic — Effective harnesses for long-running agents: https://www.anthropic.com/research/effective-harnesses-for-long-running-agents  
[3] Anthropic — Harness design for long-running application development: https://www.anthropic.com/research/harness-design-long-running-apps  
[4] Anthropic — Demystifying evals for AI agents: https://www.anthropic.com/research/demystifying-evals-for-ai-agents  
[5] Claude Code — Hooks reference: https://code.claude.com/docs/en/hooks  
[6] Claude Code — Configure permissions: https://code.claude.com/docs/en/permissions  
[7] Claude Code — Configure the sandboxed Bash tool: https://code.claude.com/docs/en/sandboxing  
[8] Claude Code — Settings files and precedence: https://code.claude.com/docs/en/settings  
[9] Claude Code — Create custom subagents: https://code.claude.com/docs/en/sub-agents  
[10] Claude Code — Test plugins with evals: https://code.claude.com/docs/en/plugin-evals
