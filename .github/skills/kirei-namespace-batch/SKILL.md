---
name: kirei-namespace-batch
description: "Procedura jednego batcha migracji w KireiBPM: relokacja pakietów Java org.bonitasoft -> org.kireibpm, zmiana bundle ID / Bundle-SymbolicName / runtime ID w Studio (Tycho, OSGi, plugin.xml, exsd, e4xmi), migracja konektora lub actorfiltra, gate'y budowania per repo, pomiar metryk old/new, commit i raport. Use when: migruj pakiet, zmień bundle ID, domknij fallout, policz referencje legacy, uruchom gate."
argument-hint: "<repo> <zakres: pakiet | plugin | rodzina ID | konektor>"
---

# Batch migracji namespace KireiBPM

Jeden batch = jedno repo, jeden spójny zakres, jeden zielony gate, jeden commit, jeden raport.
Zasady nadrzędne: `kireibpm-general/AGENTS.md`.
Oddzielny backup `wip/*` przy czerwonym lub nieuruchomionym gate nie jest ukończonym batchem;
obowiązuje go procedura bezpieczeństwa i zatwierdzenia push z polityki gałęzi.

## 1. Rozpoznanie (bez zmian)

```bash
S=kireibpm-general/.github/skills/kirei-namespace-batch/scripts/scan-namespace.sh
$S kireibpm-org-clone/<repo>                      # old/new całego repo
$S kireibpm-org-clone/<repo> 'web\.designer\.controller'   # old/new w zakresie batcha
git -C kireibpm-org-clone/<repo> grep -l -E '(org|com)\.bonitasoft\.<scope>' -- . ':!**/target/**' ':!**/bin/**'
```

- Metryka = liczba pasujących **linii w plikach śledzonych przez git** (bez `target/ bin/ build/`).
  Starsze liczby w `repo.md` (do 2026‑03) liczone były inną metodą – przy pierwszym odświeżeniu
  dashboardu zaznacz re-baseline.
- Zrób listę: pliki do relokacji, pliki konsumentów (importy, FQCN w `plugin.xml`, `MANIFEST.MF`,
  `*.exsd`, `*.e4xmi`, `*.genmodel`, `pom.xml`, zasoby testowe pod `src/test/resources/org/bonitasoft/...`).
- Sprawdź, czy zakres nie dotyka compat surface (AGENTS.md pkt 5). Jeśli dotyka – zatrzymaj się.

## 2. Wybór typu batcha

| Typ | Co zmieniasz | Czego NIE zmieniasz |
|---|---|---|
| **A. Pakiety Java** | katalog `src/.../org/bonitasoft/...` → `org/kireibpm/...`, deklaracje `package`, importy, `Bundle-Activator`, `Export-Package`, FQCN w `plugin.xml`/`exsd`/`e4xmi`, zasoby testowe | `Bundle-SymbolicName`, `PLUGIN_ID`, `Fragment-Host`, semantyczne ID komend/widoków |
| **B. Bundle ID (identity PDE/OSGi)** | nazwa katalogu pluginu, `Bundle-SymbolicName`, `artifactId`, `.project`, wpis w reactorze `bundles/plugins/pom.xml`, `feature.xml`, `Require-Bundle`/`Fragment-Host` u konsumentów, `bundleclass://` w `e4xmi`, `meta.schema plugin` w `exsd`, `PLUGIN_ID` | semantyczne ID extension pointów / komend (osobny typ C) |
| **C. Semantyczne runtime ID** | ID komend, widoków, perspektyw, extension pointów, property testerów, menu/coolbar – u ownera **i** u wszystkich konsumentów w jednym batchu, także w testach SWTBot | nic nie zostawiaj jako compat fallback, chyba że zlecenie tak mówi |
| **D. Konektor / actorfilter / archetyp** | `groupId` → `org.kireibpm.*`, pakiety Java (jak A), `connector.id`/definicje `.def`/`.impl`, README, NOTICE, CI workflow na org `kireibpm` | nagłówki prawne upstream, wersja semantyczna linii `1.0.x` |

Typ B i C dla jednej rodziny rób jako **osobne** batche po A. Przykład planu: `todo-studio-expression-editor-bundle-id.md`.

## 3. Wykonanie

1. `git -C <repo> status --porcelain | grep -Ev '\.project$|\.settings/|\.DS_Store'` – musi być pusto
   (realne zmiany), inaczej raportuj i czekaj.
2. Relokacja przez `git mv` (zachowuje historię). Po przeniesieniu – `rg` / `grep -R` po starym FQCN
   w całym repo z wykluczeniem `target/`.
3. Wildcard importy (`import org.bonitasoft....*;`) zamieniaj na jawne importy klas, które zostały
   w starym namespace – to główne źródło falloutu w stanie mieszanym.
4. Spring: jeżeli przenosisz beany między pakietami, sprawdź `scanBasePackages` w klasie `Main`.
5. Testy z dostępem `protected` do klasy, która zmieniła pakiet – przenieś test razem z klasą, nie
   zmieniaj widoczności na `public`.
6. Zasoby testowe pod `src/test/resources/org/bonitasoft/...` przenieś razem z `getResourceAsStream`.

## 4. Gate (wybierz właściwy, nie wymyślaj)

```bash
export JAVA_HOME=$(/usr/libexec/java_home -v 17)

# kireibpm-studio – pełny reactor bez testów (~2–3 min), wznowienie: -rf :<artifactId>
# ZAWSZE ./mvnw (3.9.5) – globalny mvn 3.10 nie startuje z Tycho 4.0.5
./mvnw -P 'default,it,!all-in-one' -DskipTests package
# szybki pre-check samego bundles/plugins:
./mvnw -f bundles/plugins/pom.xml -DskipTests validate

# kireibpm-ui-designer
./mvnw -pl backend/contract,backend/webapp -DskipITs test

# kireibpm-ui-designer-artifact-builder
./mvnw -pl model,common,artifact-builder,generator-angularjs -am spotless:apply
./mvnw -pl model,common,artifact-builder,generator-angularjs -am -DskipITs test

# kireibpm-engine
./gradlew build            # + publishToMavenLocal jeśli Studio ma to konsumować

# konektory / actorfiltry / archetypy
./mvnw verify   (lub ./gradlew build – sprawdź wrapper w repo)
```

Pułapki (zweryfikowane):
- Studio: JDT LS / GradleServer z VS Code piszą do `target/classes` równolegle z Tycho → zielony build,
  a JAR‑y z `Unresolved compilation problems`. Przed `clean package` zatrzymaj te procesy.
- Studio: `validate` zielony nie oznacza, że `test` przejdzie – rozwiązywanie zależności Tycho w fazie
  `test` ma pre-existing problemy; nie próbuj ich naprawiać w batchu namespace.
- Studio: po migracji `org.kireibpm.engine.*` wygenerowane `target/MANIFEST.MF` i `p2content.xml`
  nadal pokazują stare pakiety – ignoruj.
- artifact-builder `common`: namespace mieszany per subpakiet – nie rób szerokich replace
  `org.*.web.designer.common`, tylko per subpakiet.
- Pełny build Studio wymaga wcześniej w `~/.m2`: engine (`bonita-common`, `bonita-client`),
  `ui-designer-artifact-builder` 1.0.10, `ui-designer backend/contract+webapp`, `data-repository`.
  Kolejność: `BUILDING_KIREIBPM.md`.

Czerwony gate → max 2 iteracje naprawy falloutu własnego batcha. Potem raport FAILURE.

## 5. Commit

```bash
git -C <repo> add -A <ścieżki batcha>          # nigdy `git add -A` bez ścieżek
git -C <repo> status --porcelain | grep -Ev '\.project$|\.settings/|\.DS_Store'   # tylko Twoje pliki
git -C <repo> commit -m "<typ>(<moduł>): migrate <zakres> to org.kireibpm"
git -C <repo> status --untracked-files=all | grep 'org/kireibpm' && echo "UWAGA: katalog nie wszedł do commita"
```

Bez `git push`. Jeśli repo ma politykę gałęzi feature – pracuj na `feature/<issue>-<opis>`, w przeciwnym
razie zgodnie ze zleceniem.

## 6. Raport

Dokładnie kontrakt z `AGENTS.md` (REPO / BRANCH / COMMIT / BATCH / GATE / METRYKI / POZA ZAKRESEM /
NASTĘPNY KROK). Metryki podaj z `scan-namespace.sh` dla zakresu batcha **i** całego repo.
