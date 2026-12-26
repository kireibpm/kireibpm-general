# KireiBPM — zasady pracy agentów AI

KireiBPM to fork Bonita Community 2024.2 (55 repo w org GitHub `kireibpm`), rebrandowany i migrowany
z namespace `org.bonitasoft` / `com.bonitasoft` do `org.kireibpm`. Te zasady obowiązują każdego agenta
i każdy skill w tym workspace. Szczegóły są w dokumentach — tutaj tylko to, co niezmienne.

## Źródła prawdy

| Co | Gdzie |
|---|---|
| Kronika (append-only, 1 linia = 1 zdarzenie) | `kireibpm-general/history.md` |
| Dashboard migracji namespace | `kireibpm-general/repo.md` |
| Kolejność i komendy builda | `kireibpm-general/BUILDING_KIREIBPM.md` |
| Polityka gałęzi / wersji / tagów | `kireibpm-general/BRANCHING_AND_RELEASE_POLICY.md` |
| Decyzje brandingowe i compat surface | `kireibpm-general/REBRANDING_NOTES.md` |
| Kod — 55 repo | `kireibpm-org-clone/<repo>/`, remote tylko `github.com/kireibpm/*`, gałąź `main` |
| Skrypty operacyjne | `kireibpm-general/kireibpm-scripts/` |
| Wiedza agenta (pułapki, fakty zweryfikowane) | `/memories/repo/*` |

Kanoniczna kopia `kireibpm-general` to ta w katalogu głównym workspace. Kopia
`kireibpm-org-clone/kireibpm-general` jest tylko lustrem org i może być w tyle.

## Niezmienniki

1. **Gotowy batch → zielony gate → commit → wpis.** Zakończony batch kodu ma zielony gate,
   jeden commit i linię w `history.md`. Nie czeka na inne repo przed przedstawieniem do pushu.
   Osobny commit kopii zapasowej `wip/*` może mieć czerwony lub nieuruchomiony gate, ale nie jest
   gotowym batchem; jego stan, gate i ryzyka należy zapisać w kronice.
2. **Czerwony gate = stop dla ukończenia i main.** Maksymalnie 2 próby naprawy falloutu własnego
   batcha. Wartościową niedokończoną pracę można zabezpieczyć na osobnej gałęzi `wip/*` zgodnie z
   polityką gałęzi, nigdy nie łącząc jej do `main` bez zielonego gate. Pre-existing / środowiskowe
   błędy poza zakresem batcha raportuj, nie naprawiaj „przy okazji”.
3. **Nic nie wychodzi na zewnątrz bez człowieka.** `git push`, `npm publish`, `mvn deploy`, `gh release`,
   usuwanie gałęzi — wyłącznie po jawnym potwierdzeniu użytkownika w tej samej rozmowie. Push istniejących,
   zakończonych batchy i kopii WIP wykonuje wyłącznie `KireiHistorian`, po pokazaniu dokładnego remote,
   gałęzi i pełnego zakresu commitów oraz osobnym jawnym potwierdzeniu każdego pushu; nigdy nie używa
   force-pusha. Po wysłaniu raportuje SHA jako punkt powrotu.
4. **Jeden pisarz kroniki.** `history.md`, `repo.md` i `/memories/repo` edytuje tylko agent `KireiHistorian`;
   `history.md` i `repo.md` wyłącznie przez dopisywanie, bez zmieniania istniejących linii.
   Pozostali zwracają raport w formacie poniżej.
5. **Compat surface zostaje legacy, dopóki nie zdecydowano inaczej:** semantyczne ID `org.bonitasoft.studio.actors.*`,
   `Automatic-Module-Name` w identity, alias `org.bonitasoft.portal -> org.kireibpm.portal`, nagłówki prawne
   `Copyright ... BonitaSoft`, `corporateName`, sonda Maven Central `org.bonitasoft.engine:bonita-engine:7.12.1`
   w `BonitaMavenConfigurationManager` (publiczny artefakt, `org.kireibpm.engine` nie jest na Central).
   Product id Studio to `org.kireibpm.studio.product` (decyzja 2026-10-30; legacy
   `org.bonitasoft.studio.product` nie jest już wspierany).
6. **Metryki namespace liczymy bez szumu:** pomijaj `target/`, `bin/`, `build/`, `node_modules/`, `.gradle/`.
   Wygenerowane `target/MANIFEST.MF` i `p2content.xml` mogą pokazywać stare pakiety mimo zielonego builda.
7. **Szum IDE to nie praca.** Setki zmodyfikowanych `.project` / `.settings/*.prefs` w `kireibpm-studio` i
   `kireibpm-process-model` pochodzą z Red Hat Java / Gradle extension. Nie commituj ich jako części batcha
   ani WIP i nie traktuj jako „przerwanej pracy”. Nie commituj `.DS_Store`, sekretów ani generated/cache.
8. **Nie czytaj całego `history.md`.** Linie mają po kilka tysięcy znaków. Używaj
   `grep -E '^2026-MM' history.md | cut -c1-300` albo `tail -n 5`. Dashboard czytaj z `repo.md`.

## Toolchain

- JDK 17 (`export JAVA_HOME=$(/usr/libexec/java_home -v 17)`), Node 22, Maven i Gradle **tylko przez wrappery repo**
  (`./mvnw`, `./gradlew`). Globalny `/opt/homebrew/bin/mvn` 3.10 nie działa z Tycho 4.0.5 w Studio
  (`No implementation for MavenTargetLocationFactory was bound`).
- Gate Studio: `JAVA_HOME=$(/usr/libexec/java_home -v 17) ./mvnw -P 'default,it,!all-in-one' -DskipTests package`
  (wznowienie po błędzie: `-rf :<artifactId>`). Przed pełnym `clean package` zatrzymaj JDT LS / GradleServer
  — wyścig na `target/classes` daje JAR-y z `Unresolved compilation problems`.
- Gate ui-designer: `./mvnw -pl backend/contract,backend/webapp -DskipITs test`.
- Gate artifact-builder: `./mvnw -pl model,common,artifact-builder,generator-angularjs -am -DskipITs test`.
- Gate engine: `./gradlew build` (publikacja lokalna: `publishToMavenLocal`).
- Target platform Studio: self-hosted P2 `https://p2.kireibpm.org/bonita/4.30`.

## Kontrakt raportu (zwracany przez każdego specjalistę)

```
REPO: <nazwa>            BRANCH: <gałąź>         COMMIT: <hash lub "brak">
BATCH: <jedno zdanie co zrobiono>
GATE: <komenda> -> <SUCCESS|FAILURE> (<czas, liczba testów jeśli znane>)
METRYKI: old=<n> new=<n> (zakres: <scope>)
POZA ZAKRESEM / RYZYKA: <lista lub "brak">
NASTĘPNY KROK: <jedno zdanie>
```

`KireiHistorian` przepisuje ten raport 1:1 do linii w `history.md` w formacie:
`YYYY-MM-DD <repo>: <opis batcha>, commit <hash> — <gate i wynik>; metryki <old/new>; <uwagi>.`
