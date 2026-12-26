# KireiBPM — dashboard migracji namespace

Aktualizacja: 2026-12-25
Snapshot: 2026-12-25 (scan-namespace.sh, pliki śledzone przez git)

## Legenda

- **TODO** — występują tylko legacy referencje (`org.bonitasoft` / `com.bonitasoft`), brak nowych
- **IN_PROGRESS** — występują jednocześnie stare i nowe referencje
- **READY** — brak starych referencji i obecne nowe referencje
- **NO_SIGNAL** — brak zarówno starych, jak i nowych referencji

## Podsumowanie (53 repo)

| Status | Count |
|---|---:|
| TODO | 36 |
| IN_PROGRESS | 12 |
| READY | 1 |
| NO_SIGNAL | 4 |

## Stan bieżący repozytoriów

| Repo | Status | Old | New | Last updated | Notes |
|---|---|---:|---:|---|---|
| kireibpm-studio | IN_PROGRESS | 8337 | 34027 | 2026-11-11 | Namespace Java zmigrowany w bundles/plugins; otwarte: bundle-ID `expression.editor` (todo-studio-expression-editor-bundle-id.md), compat surface wg AGENTS.md pkt 5; szczegóły batchy w history.md |
| kireibpm-web-pages | IN_PROGRESS | 62 | 44 | 2026-12-25 | Dużo danych historycznych |
| kireibpm-distrib | IN_PROGRESS | 53 | 27 | 2026-11-11 | Wykluczono legacy `bonita-common` z WAR; szczegóły w history.md. |
| kireibpm-artifacts-model | IN_PROGRESS | 30 | 1548 | 2026-02-22 | Przewaga nowych refs, zostały legacy |
| kireibpm-admin-application | IN_PROGRESS | 12 | 35 | 2026-11-15 | Końcowa faza cleanup |
| kireibpm-js-components | IN_PROGRESS | 8 | 119 | 2026-03-12 | Głównie docs/demo/dist |
| kireibpm-engine | IN_PROGRESS | 6 | 32896 | 2026-03-30 | Pozostałości celowe (validator/test/plugin/bin) |
| kireibpm-portal-js | IN_PROGRESS | 4 | 389 | 2026-03-12 | Celowy alias kompatybilności |
| kireibpm-super-admin-application | IN_PROGRESS | 4 | 25 | 2026-11-11 | Końcowa faza cleanup |
| kireibpm-ui-designer | IN_PROGRESS | 3 | 1054 | 2026-11-21 | Legacy aliasy lokalnego POM i frontend/yarn.lock znormalizowane; szczegóły w history.md |
| kireibpm-application-directory | IN_PROGRESS | 2 | 16 | 2026-11-21 | Końcowa faza cleanup |
| kireibpm-user-application | IN_PROGRESS | 1 | 12 | 2026-11-11 | Końcowa faza cleanup |
| kireibpm-ui-designer-artifact-builder | READY | 0 | 2387 | 2026-03-30 | Migracja zakończona (58 batchy, old=0); szczegóły w history.md |
| kireibpm-process-model | TODO | 12162 | 0 | 2026-02-21 | Duży monolit legacy |
| kireibpm-java-client | TODO | 964 | 0 | 2026-02-21 | Brak nowych refs |
| kireibpm-project-maven-plugin | TODO | 543 | 0 | 2026-02-21 | Brak nowych refs |
| kireibpm-connector-ai | TODO | 241 | 0 | 2026-02-21 | Connector batch |
| kireibpm-userfilters | TODO | 221 | 0 | 2022-07-11 | Batch migracyjny |
| kireibpm-connector-rest | TODO | 143 | 0 | 2026-02-21 | Connector batch |
| kireibpm-rest-api-extension-archetype | TODO | 142 | 0 | 2026-01-29 | Archetype batch |
| kireibpm-actorfilter-archetype | TODO | 114 | 0 | 2024-10-17 | Archetype batch |
| kireibpm-connector-email | TODO | 97 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-cmis | TODO | 74 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-uipath | TODO | 66 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-archetype | TODO | 57 | 0 | 2026-02-21 | Archetype batch |
| kireibpm-connector-document-converter | TODO | 49 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-googlecalendar-V3 | TODO | 45 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-webservice | TODO | 33 | 0 | 2026-02-21 | Connector batch |
| kireibpm-page-authorization-rules | TODO | 32 | 0 | 2017-10-11 | Brak nowych refs |
| kireibpm-connector-salesforce | TODO | 30 | 0 | 2026-02-21 | Connector batch |
| kireibpm-actorfilter-custom-user-info | TODO | 29 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-actorfilter-same-task-user | TODO | 29 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-connector-document-templating | TODO | 26 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-twitter | TODO | 25 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-database | TODO | 24 | 0 | 2026-02-21 | Connector batch |
| kireibpm-actorfilter-initiator-manager | TODO | 23 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-actorfilter-initiator | TODO | 19 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-actorfilter-user-manager | TODO | 19 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-rest-api-extension-user-information-example | TODO | 19 | 0 | 2023-03-27 | Przykład rozszerzenia |
| kireibpm-connector-groovy | TODO | 18 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-slack | TODO | 18 | 0 | 2025-10-07 | Connector batch |
| kireibpm-connector-ldap | TODO | 16 | 0 | 2026-02-21 | Connector batch |
| kireibpm-actorfilter-single-user | TODO | 14 | 0 | 2026-02-21 | Actorfilter batch |
| kireibpm-connector-sap | TODO | 13 | 0 | 2026-02-21 | Connector batch |
| kireibpm-connector-shell-script | TODO | 13 | 0 | 2026-02-21 | Connector batch |
| kireibpm-openapi | TODO | 6 | 0 | 2025-09-11 | Brak nowych refs |
| kireibpm-web-devtools | TODO | 6 | 0 | 2023-03-27 | Brak nowych refs |
| kireibpm-theme-archetype | TODO | 4 | 0 | 2025-08-13 | Archetype batch |
| kireibpm-data-repository | TODO | 3 | 0 | 2023-12-22 | Pojedyncze legacy referencje |
| kireibpm-action-release-connector | NO_SIGNAL | 0 | 0 | 2025-10-06 | Brak sygnału tekstowego |
| kireibpm-platform-releases | NO_SIGNAL | 0 | 0 | 2023-11-17 | Brak sygnału tekstowego |
| kireibpm-widget-builder | NO_SIGNAL | 0 | 0 | 2020-12-02 | Brak sygnału tekstowego |
| kireibpm-widget-contrib | NO_SIGNAL | 0 | 0 | 2023-03-27 | Brak sygnału tekstowego |

## Repo poza sygnałem namespace

| Repo | Last updated | Notes |
|---|---|---|
| kireibpm-web-components | 2026-03-12 | Repo nie uczestniczy w dashboardzie migracji namespace (`old/new` nie daje sensownego sygnału), ale w dniach 2026-03-11/12 domknięto fork operacyjnie: licencje `GPL-2.0-or-later`, działający workflow Crowdin z `KIREIBPM_CI_PAT`, repo-local workaround npm na TLS interception oraz przygotowany bezpieczny wariant CA + odświeżony flow publikacji npm dla `@kireibpm/search-box`, `@kireibpm/pagination-selector`, `@kireibpm/query-selector`. |

## Metodyka

- Dashboard jest oparty o skan tekstowy (`org\.bonitasoft|com\.bonitasoft` vs `org\.kireibpm|com\.kireibpm`).
- Liczniki obejmują także testy, docs i część artefaktów wygenerowanych; wynik traktować jako wskaźnik postępu.
- Od 2026-10-30 liczniki pochodzą ze `scan-namespace.sh` (linie w plikach śledzonych przez git, z wykluczeniem `target/`, `bin/`, `build/`, `node_modules/`, `.gradle/`); nie porównywać wprost z wartościami sprzed tej daty.
- Skrypt zwraca też `kireibpm-general` (dokumentacja, nie kod) — pomijany w tabeli.
