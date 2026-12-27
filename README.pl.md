# mk-skills

[English](README.md) · [Polski](README.pl.md)

Mała kolekcja skilli dla agentów (foldery z `SKILL.md`) do Claude Code, Codex,
Antigravity i Cursor. Jedno repozytorium, jeden instalator.

## Skille

| Skill | Co robi | Wywołanie |
|---|---|---|
| [`mk-boss`](skills/mk-boss/SKILL.md) | Tryb orkiestry: model sesji jest „szefem”, który planuje i zleca pracę tańszym modelom subagentów (drabinka modeli; drobne rzeczy robi sam), a potem wyrywkowo sprawdza wyniki. Może też w określonych momentach zapytać mocniejszy model (doradca lub ekspert). Cel: ta sama jakość przy niższym koszcie. Działa tylko na Twoją wyraźną prośbę. | `/mk-boss:mk-boss` (wtyczka), `/mk-boss` lub `$mk-boss` (`install.sh`) |
| [`mk-prompt`](skills/mk-prompt/SKILL.md) | Zamienia chaotyczny lub podyktowany tekst w jeden krótki, uporządkowany prompt do przejrzenia przed wysłaniem. Także Quick Action w macOS i skrypt powłoki. Dodaje sekcję „Tryb pracy” i dobiera pasujące skille z zainstalowanych. W czacie najpierw zadaje do trzech krótkich pytań o realne luki, potem uzupełnia prompt o to, co dopiszesz. | `/mk-prompt:mk-prompt` (wtyczka), `/mk-prompt` lub `$mk-prompt` (`install.sh`) |
| [`mk-progress`](skills/mk-progress/SKILL.md) | Prowadzi plan zadania wieloetapowego jako listę odhaczaną na bieżąco: w natywnej liście agenta albo jako krótki tekst z linią postępu. W Claude Code robi to [mod MK Progress](plugins/mk-progress/README.md); skill jest dla Codex, Antigravity i Cursor (albo Claude Code bez moda). | `/mk-progress` lub `$mk-progress` (`install.sh`) |

Wtyczki ze skilli nie mają wersji: każdy push na `main` to aktualizacja. Wydanie repozytorium to 0.9.1 (zobacz [CHANGELOG.md](CHANGELOG.md)). Dodanie skilla to jeden nowy folder w `skills/` i jeden wiersz w tabeli.

## Mody

Mody to wtyczki Claude Code zmieniające interfejs samego Claude. Wymagają wersji Claude Code z obsługą modów i hooków wtyczek i instalują się wyłącznie przez marketplace wtyczek (niżej), nie przez `install.sh`.

| Mod | Co robi | Wersja |
|---|---|---|
| [`mk-progress`](plugins/mk-progress/README.md) | Mod do Claude Code: boczny panel z kartami subagentów na żywo (krab Clawd w kolorze modelu, kroki, czas, tokeny, koszt) i fioletowy pasek postępu zadań nad promptem. Jego listę zadań dla pozostałych agentów daje [skill `mk-progress`](skills/mk-progress/SKILL.md). | 0.10.0 |

## Claude Code: wtyczki

To repozytorium jest jednym marketplace'em wtyczek Claude Code, `mk-skills`. Każdy skill (`mk-boss`, `mk-prompt`) i każdy mod (`mk-progress`) jest w nim wtyczką, więc instalujesz wszystko albo tylko wybrane. Skille wtyczek wywołuje się jako `/<wtyczka>:<skill>`: `/mk-boss:mk-boss` i `/mk-prompt:mk-prompt`. Skille zainstalowane przez `install.sh` (sekcje niżej) nie mają prefiksu wtyczki: `/mk-boss`, `/mk-prompt`. Dla każdego skilla używaj jednej drogi, nie obu. Skill `mk-progress` nie ma własnej wtyczki: w Claude Code zainstaluj mod, gdzie indziej użyj `install.sh`.

```
/plugin marketplace add KasprowiczM/mk-skills
/plugin install mk-boss@mk-skills
/plugin install mk-prompt@mk-skills
/plugin install mk-progress@mk-skills
```

Albo z powłoki, skryptem pomocniczym (zakres user):

```bash
git clone https://github.com/KasprowiczM/mk-skills.git && cd mk-skills
scripts/claude-plugins.sh list
scripts/claude-plugins.sh install all            # albo: install mk-boss mk-progress
scripts/claude-plugins.sh update all             # odśwież marketplace i wtyczki
```

**Aktualizacja.** `/plugin marketplace update mk-skills`, potem `/plugin update <nazwa>@mk-skills` (albo `update` ze skryptu). Wtyczki ze skilli nie mają wersji, więc każdy commit na `main` to aktualizacja; `mk-progress` aktualizuje się, gdy zmieni się wersja w `plugin.json`. Zrestartuj Claude Code lub użyj `/reload-plugins`.

**Automatyczna aktualizacja.** W `/plugin` wejdź w Marketplaces, wybierz `mk-skills` i włącz auto-update, albo ustaw w `~/.claude/settings.json`:

```json
{ "extraKnownMarketplaces": { "mk-skills": { "source": { "source": "github", "repo": "KasprowiczM/mk-skills" }, "autoUpdate": true } } }
```

Kolejne sekcje (`install.sh`) dotyczą Codex, Antigravity, Cursora albo Claude Code bez wtyczek.

## Wymagania

- macOS lub Linux z `bash` (3.2 lub nowszy). Instalator nie potrzebuje niczego
  poza standardowymi narzędziami (`cp`, `awk`, `mkdir`).
- Co najmniej jeden obsługiwany agent: Claude Code (CLI lub zakładka Code w
  aplikacji), Codex (CLI lub aplikacja ChatGPT/Codex), Antigravity (IDE lub
  `agy`), Cursor (IDE lub `cursor-agent`). OpenCode nie jest obsługiwany.
- `mk-prompt` w czacie działa bez niczego dodatkowego; jego skrypt
  i Quick Action wymagają zainstalowanego i zalogowanego Claude Code CLI
  (Quick Action: macOS).
- `mk-boss` wymaga agenta, który umie uruchamiać subagentów; bez nich
  pracuje sam. Działa tylko na wyraźną prośbę. Stan testów
  dla każdego agenta jest w tabeli poniżej.

## Instalacja

```bash
git clone https://github.com/KasprowiczM/mk-skills.git
cd mk-skills
bash install.sh --harness claude --skill all --dry-run   # podgląd
bash install.sh --harness claude --skill all             # instalacja
```

Jeśli masz mod MK Progress, nie instaluj w Claude Code skilla `mk-progress`: pozostałe zainstaluj po nazwie.

Flagi: `--harness <claude|codex|antigravity|cursor|all>`, `--skill <nazwa|all>`,
`--dry-run` (nic nie zmienia), `--link` (dowiązanie symboliczne do tego
repozytorium zamiast kopii, więc `git pull` aktualizuje skill), `--force`
(zastąp istniejący folder; bez tego istniejący folder jest pomijany).
Instalator wypisuje, co zrobił, i zapisuje to w `~/.mk-skills/manifest`.
Po instalacji uruchom nową sesję.

### Gdzie trafiają skille i jak je wywołać

| Agent | Folder skilli użytkownika | Źródło | Wywołanie | `mk-boss`: delegowanie w dół | `mk-boss`: konsultacja w górę |
|---|---|---|---|---|---|
| Claude Code | `~/.claude/skills` | potwierdzone ([docs](https://code.claude.com/docs/en/skills)) | `/mk-boss` (`/mk-boss:mk-boss` to forma wtyczki) | przetestowane | przetestowane (`Agent` z mocniejszym modelem; Fable i zakładka Code w aplikacji nieprzetestowane) |
| Codex | `~/.agents/skills` | potwierdzone ([docs](https://learn.chatgpt.com/docs/build-skills)) | `$mk-boss` lub `/skills` (CLI/IDE), `@` w ChatGPT | przetestowane | przetestowane (`spawn_agent` i zapasowe `codex exec`; aplikacja nieprzetestowana) |
| Antigravity | `~/.gemini/config/skills` | potwierdzone ([docs](https://antigravity.google/docs/skills)) | `/mk-boss` (aplikacja i CLI), lub nazwa w wiadomości | przetestowane dla pomocnika flash (CLI) | przetestowane jednorazowym `agy --model ...` (CLI); pomocnik `pro` to druga opinia, nie mocniejszy model |
| Cursor | `~/.cursor/skills` | potwierdzone ([docs](https://cursor.com/docs/skills)) | wpisz `/` w czacie Agenta i wybierz | częściowo (`model` w Task potwierdzony w `cursor-agent`; bez próby od wyższego szefa; IDE nieprzetestowane) | przetestowane w `cursor-agent` (`model` w Task i pomocnik doradca po nazwie; Fable i IDE nieprzetestowane) |

`mk-boss` nigdy nie startuje sam: tylko na Twoją prośbę (zobacz Użycie). `mk-prompt` i `mk-progress` mogą też załadować się, gdy wiadomość pasuje do ich opisu.

Wyniki testów pochodzą z 2026-12-22 (Claude Code 2.1.355, codex-cli 0.179.0,
agy 1.6.2, cursor-agent 2.0.25; bez interfejsu, z promptami tylko do odczytu) i
są zapisane w [`EVIDENCE.md`](skills/mk-boss/EVIDENCE.md) (po angielsku).
Tam też zapisano, którzy pomocnicy zostali uruchomieni pod obecnymi nazwami.

Ścieżki sprawdzono w oficjalnej dokumentacji 2026-11-19. Dokumentacja się
zmienia; jeśli ścieżka przestanie działać, zgłoś issue. Uwagi:

- Cursor i Antigravity czytają definicje subagentów z osobnych folderów
  (`~/.cursor/agents`, `~/.gemini/config/agents`; dokumentacja:
  [Cursor](https://cursor.com/docs/subagents),
  [Antigravity](https://antigravity.google/docs/subagents)). `install.sh`
  kopiuje tam pomocników `mk-boss` (`skills/mk-boss/helpers/`). Szczegóły w
  [docs/harnesses.md](docs/harnesses.md) (po angielsku).
- Cursor czyta też `~/.agents/skills`, `~/.claude/skills` i `~/.codex/skills`
  (a definicje subagentów także z `~/.claude/agents` i `~/.codex/agents`);
  instaluj w jednym miejscu, żeby uniknąć duplikatów.
- Folder osobistych skilli Claude Code nie jest czytany przez Cowork ani sesje
  w chmurze.

## Użycie

### mk-boss

Działa tylko na wyraźną prośbę: „mk-boss”, „boss mode”, „orchestrator mode”, „orkiestra”, „jesteś szefem”, „zleć subagentom”, „taniej”, „deleguj do tańszych modeli”, "delegate to cheaper models", a dla części w górę „doradca”, "advisor", „zapytaj mocniejszy model”, "consult a stronger model". Nigdy nie startuje sam przy zwykłym zadaniu wieloetapowym; co najwyżej zaproponuje się jednym zdaniem. Wywołaj go jako `/mk-boss:mk-boss` (wtyczka) albo `/mk-boss` / `$mk-boss` (`install.sh`), albo powiedz jedną z fraz powyżej. Przykłady:

- „Użyj mk-boss: podziel tę migrację na zlecenia dla tańszych modeli i
  sprawdź wyniki.”
- „mk-boss, boss mode: zleć to subagentom i sprawdź wyniki.”
- „Jesteś szefem, deleguj implementację, trzymaj koszt nisko.”

Na starcie skill czyta jeszcze jeden plik, przewodnik Twojego agenta
(`skills/mk-boss/harness/<nazwa>.md`): drabinkę modeli, dokładne wywołania i
pułapki. Deleguje tylko do tańszych szczebli. Stan drabinek na 2026-12-22:
Claude (Fable 5.2, Opus 5.6, Sonnet 5.6, Haiku 5.5), GPT (6.3 Astra, 6.2 Sol,
6.1 Terra, 6 Luna), Gemini (Carbon nad Neon, niżej Helium), a w Cursorze Grok 4.7
nad Composer 2.5 z doradcą Opus 5.6, obok szczebli Claude. Porównaj je z własną
listą modeli; jak je zmienić, opisuje rozdział "Updating a ladder" w
[`EVIDENCE.md`](skills/mk-boss/EVIDENCE.md) (po angielsku).

To, co powiesz w rozmowie, ma pierwszeństwo przed Twoimi stałymi instrukcjami
(`AGENTS.md`, `CLAUDE.md` albo sekcja "Local settings" na końcu skilla), a one
przed samym skillem.

#### Konsultacja z mocniejszym modelem (w górę)

Praca idzie tylko w dół drabinki; pytania mogą iść w górę: jedna odpowiedź
**doradcy** albo jeden **ekspercki** przegląd tylko do odczytu od najbliższego
modelu wyżej, w określonych momentach (na przykład przed zapisem na produkcji
albo gdy ta sama usterka wraca po dwóch próbach), z budżetem trzech wywołań na
etap. Pełna lista momentów jest w [`SKILL.md`](skills/mk-boss/SKILL.md).
Szczebel oznaczony "consent" wymaga Twojej zgody przed pierwszym wywołaniem.
Powiedz „doradca”, "advisor" albo „zapytaj mocniejszy model”, żeby poprosić o to
wprost. W Claude Code jest to wywołanie `Agent` z następnym modelem w górę;
wbudowany doradca jest przestarzały i zostanie wyłączony 2027-01-05.

### mk-prompt

Frazy: „mk-prompt”, „prompt master”, „ustrukturyzuj prompt”, „przerób to na prompt”, „zrób z tego prompt”, „popraw mój prompt”, "structure this prompt", "turn this into a prompt", albo `/mk-prompt:mk-prompt` (wtyczka) / `/mk-prompt` (`install.sh`). Szkic to materiał do przepisania, a nie zadanie: nic nie jest wykonywane, dopóki nie powiesz „wykonaj” lub "go". Powiedz „bez pytań” lub "no questions", żeby pominąć pytania doprecyzowujące.

W czacie nie wymaga niczego. Skrypt i Quick Action wymagają zainstalowanego i
zalogowanego Claude Code CLI (`claude`); model zmienisz zmienną
`PROMPT_MASTER_MODEL` (domyślnie `sonnet`; dla Quick Action użyj `--model`); `PROMPT_MASTER_CLAUDE` ustawia ścieżkę do programu `claude`, jeśli nie zostanie znaleziony. Przy każdym problemie
(brak CLI, błąd, przekroczony czas, pusta odpowiedź) skrypt zwraca Twój tekst
bez zmian.

Tryb pracy i dobór skilli: gdy agent widzi zainstalowane skille (albo skrypt je
znajdzie, patrz niżej), prompt może wskazać pasujące skille w „Narzędzia i
zasoby”, wymienić do czterech specjalistów w „Rola”, a przy zadaniu
wieloetapowym dodać sekcję „Tryb pracy”, np. z poleceniem pracy w trybie
orkiestry `mk-boss`. Skill orkiestry albo wyszukiwania skilli jest wymieniany tylko w tej sekcji. Skrypt buduje listę ze zmiennej
`PROMPT_MASTER_SKILLS_DIR` albo domyślnie z folderu skilli, w którym jest
zainstalowany ten skill (do 60 skilli, po 160 znaków); folder jest używany tylko wtedy, gdy zawiera także inne skille niż `mk-prompt`. Gdy `mk-prompt` jest zainstalowany jako wtyczka, ustaw `PROMPT_MASTER_SKILLS_DIR` na folder ze skillami, bo folder wtyczki zawiera tylko ten jeden skill. Znane ograniczenie: bez
listy skilli sekcja „Tryb pracy” bywa pominięta; prompt i tak przeglądasz przed
wysłaniem.

Pytania doprecyzowujące i uzupełnianie (czat): przed napisaniem agent czyta szkic
wyłącznie pod kątem realnych luk, czyli sprzeczności albo brakującego, ważnego
faktu (dla kogo, zakres, format, źródło, termin, cel), i zadaje najwyżej trzy
krótkie pytania z dwiema lub trzema opcjami, w Twoim języku. Odpowiedz krótko
albo pomiń; pominięte pytanie trafia do „Do doprecyzowania”. Jasny szkic nie
dostaje żadnych pytań. Potem dopisz do promptu notatki w dowolnym miejscu i
formie: agent wplata każdą do właściwej sekcji, pyta tylko o nowe luki i
pokazuje cały zaktualizowany prompt. Skrypt i Quick Action są nieinteraktywne
i nigdy o nic nie pytają.

Przed (podyktowany szkic):

> no to chciałbym taki skrypt, yyy, w pythonie, który przechodzi po wszystkich
> plikach csv w katalogu, nie, w katalogu i podkatalogach, i łączy je w jeden
> plik, i ma usuwać zduplikowane wiersze, a plik wynikowy ma się nazywać
> merged.csv, i żeby nie wywalał się na dużych plikach

Po:

```
## Cel
Połączyć wiele plików CSV w jeden plik bez duplikatów.

## Zadanie
Napisz skrypt w Pythonie, który:
1. Znajduje wszystkie pliki CSV w katalogu i podkatalogach.
2. Łączy je w jeden plik `merged.csv`.
3. Usuwa zduplikowane wiersze.

## Wymagania i ograniczenia
- Ma radzić sobie z dużymi plikami bez wyczerpania pamięci.

## Do doprecyzowania
- Czy wszystkie pliki mają te same kolumny?
```

Dla szkicu wieloetapowego („zbadaj trzy biblioteki, potem zbuduj import, potem
sprawdź”) przy zainstalowanym `mk-boss` wynik dostaje też sekcję w rodzaju:

```
## Tryb pracy
Zadanie ma trzy etapy. Pracuj w trybie orkiestry `mk-boss`: zleć badanie,
implementację i weryfikację osobnym subagentom.
```

Trzy sposoby użycia. Poniższe ścieżki skryptów dotyczą `install.sh` do Claude Code (`~/.claude/skills/mk-prompt/`). Przy wtyczce skrypty leżą w pamięci podręcznej wtyczek (`~/.claude/plugins/cache/mk-skills/mk-prompt/<wersja>/skills/mk-prompt/scripts/`), a ten folder zmienia się przy każdej aktualizacji. Dlatego dla Quick Action i terminala użyj stabilnej kopii: własnego klonu (`<klon>/skills/mk-prompt/scripts/`) albo instalacji `install.sh --link`.

1. **W czacie, po nazwie:** „mk-prompt: <Twój szkic>” (albo „structure this prompt: …”, „ustrukturyzuj prompt: …”). Agent może
   najpierw zadać kilka krótkich pytań, potem odpowiada samym uporządkowanym
   promptem; dopisz notatki albo poprawki (pokaże cały prompt ponownie), potem
   powiedz „wykonaj” / "go".
2. **Quick Action w macOS** (zaznacz tekst w dowolnej aplikacji, wynik zastępuje
   zaznaczenie):
   `bash ~/.claude/skills/mk-prompt/scripts/install-quick-action.sh`
   (uruchom ze stabilnej kopii: zainstalowanego folderu skilli swojego agenta albo własnego klonu; akcja
   wskazuje folder, w którym leży skrypt, więc potem go nie przenoś ani nie usuwaj, a po przeniesieniu uruchom ponownie z `--force`). Domyślna nazwa akcji to „Ustrukturyzuj prompt”. Flagi:
   `--model <nazwa>` (wpisuje `PROMPT_MASTER_MODEL=<nazwa>` do akcji; zmienne
   środowiskowe z powłoki nie docierają do akcji Usług), `--name`,
   `--services-dir`, `--force`, `--uninstall`. Skrót klawiszowy: Ustawienia
   systemowe > Klawiatura > Skróty klawiszowe > Usługi > Tekst.
   `uninstall.sh` usuwa też Quick Action zainstalowaną z kopii, którą usuwa.
3. **Terminal:** `pbpaste | ~/.claude/skills/mk-prompt/scripts/structure.sh | pbcopy`

### mk-progress

Wyzwalacze: początek zadania z dwoma lub więcej krokami albo „mk-progress”, „pasek postępu”, „pokaż postęp”, „pokaż listę zadań”, "show progress", "keep a task list". Skill ładuje się tylko po wyzwoleniu; żeby lista była zawsze, wklej te trzy linie do pliku z zasadami (`AGENTS.md`, `CLAUDE.md`, `GEMINI.md` albo reguła Cursora z `alwaysApply: true`):

```
For any task that needs two or more steps or tool calls, make a live task list first, before other tools, and update it as each step finishes; complete the last step before the final answer.
Use your native checklist tool, also when its schema must be loaded first; only a harness without one prints the checklist (✓ done, ◐ in progress, ○ pending) and one status line per step.
Skip the list only for a one-line answer with no tool calls: a task that looks simple still gets it. The mk-progress skill has the details.
```

W Codex natywna lista wymaga przełącznika w `~/.codex/config.toml`; bez niego dostaniesz listę tekstową:

```toml
[tools.update_plan]
enabled = true
```

W Claude Code użyj zamiast tego [moda MK Progress](plugins/mk-progress/README.md).

Obejmuje Codex (CLI, aplikacja ChatGPT na komputer, rozszerzenie IDE), Cursor / Grok Build (aplikacja i CLI) oraz Antigravity (CLI, IDE, aplikacja); próbę na żywo miały tylko trzy CLI (`codex`, `cursor-agent`, `agy`).

## Aktualizacja

```bash
git pull
bash install.sh --harness <ten, który instalowałeś> --skill all --force   # kopie; przy --link niepotrzebne
# użyj tej samej wartości --harness co przy pierwszej instalacji
```

### Aktualizacja z 0.2.x

W 0.3.0 zmieniono nazwy skilli: `mk-orkiestra` to teraz `mk-boss`, a
`mk-ustrukturyzuj-prompt` to `mk-prompt` (stare frazy wywołujące, jak
„orkiestra” i „ustrukturyzuj prompt”, nadal działają). Aby zaktualizować:

1. uruchom `bash uninstall.sh` (0.3.0 rozpoznaje stare nazwy zapisane przez
   0.2.x i usuwa tylko te ścieżki, także Quick Action zainstalowaną ze starej
   kopii), albo najpierw stary `uninstall.sh` z kopii 0.2.x; albo usuń ręcznie
   `mk-orkiestra`, `mk-ustrukturyzuj-prompt` i cztery pliki pomocników
   `mk-orkiestra-composer.md`, `mk-orkiestra-advisor.md`,
   `mk-orkiestra-flash.md` i `mk-orkiestra-pro.md`;
2. potem zainstaluj 0.3.0 (`bash install.sh --harness <agent> --skill all`);
3. uruchom ponownie `install-quick-action.sh --force` z nowej kopii, żeby Quick
   Action wskazywała nową ścieżkę.

## Odinstalowanie

```bash
bash uninstall.sh --dry-run
bash uninstall.sh                         # wszyscy agenci, wszystkie skille
bash uninstall.sh --harness claude --skill mk-boss
```

Usuwane jest tylko to, co zapisał `install.sh`.

## FAQ / problemy

- **Skill się nie pojawia.** Uruchom nową sesję (Antigravity CLI: `/skills
  reload`). Sprawdź, czy folder z tabeli istnieje i zawiera
  `mk-boss/SKILL.md`.
- **„skip ... (exists)”.** Cel już istnieje; użyj `--force`, aby zastąpić.
- **Subagent użył modelu szefa i nic nie zaoszczędził.** Agent zignorował wybór
  modelu albo drabinka wskazuje model, którego nie masz na koncie. Porównaj
  `skills/mk-boss/harness/<nazwa>.md` z własną listą modeli.
- **Nie znajduje pomocników w Antigravity/Cursorze.** Sprawdź, czy pliki są w
  `~/.gemini/config/agents/` / `~/.cursor/agents/`.
- **Czy to bezpieczne?** Skrypty piszą tylko do folderów powyżej i
  `~/.mk-skills`; skille to zwykły tekst. Zobacz [SECURITY.md](SECURITY.md).

## Współpraca, licencja

[CONTRIBUTING.md](CONTRIBUTING.md) · [CHANGELOG.md](CHANGELOG.md) · MIT, zobacz [LICENSE](LICENSE).
