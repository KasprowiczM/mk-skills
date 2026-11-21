# mk-skills

[English](README.md) · [Polski](README.pl.md)

Mała kolekcja skilli dla agentów (foldery z `SKILL.md`) do Claude Code, Codex,
Antigravity i Cursor. Jedno repozytorium, jeden instalator.

## Skille

| Skill | Co robi | Wywołanie |
|---|---|---|
| [`mk-boss`](skills/mk-boss/SKILL.md) | Tryb orkiestry: model sesji jest „szefem”, który planuje i zleca pracę tańszym modelom subagentów (drabinka modeli), a potem wyrywkowo sprawdza wyniki. Może też w określonych momentach zapytać mocniejszy model (doradca lub ekspert). Cel: ta sama jakość przy niższym koszcie. Działa tylko na Twoją wyraźną prośbę. | `/mk-boss:mk-boss` (wtyczka), `/mk-boss` lub `$mk-boss` (`install.sh`) |
| [`mk-prompt`](skills/mk-prompt/SKILL.md) | Zamienia chaotyczny lub podyktowany tekst w jeden krótki, uporządkowany prompt do przejrzenia przed wysłaniem. Także Quick Action w macOS i skrypt powłoki. Dodaje sekcję „Tryb pracy” i dobiera pasujące skille z zainstalowanych. W czacie najpierw zadaje do trzech krótkich pytań o realne luki, potem uzupełnia prompt o to, co dopiszesz. | `/mk-prompt:mk-prompt` (wtyczka), `/mk-prompt` lub `$mk-prompt` (`install.sh`) |

Wtyczki ze skilli nie mają wersji: każdy push na `main` to aktualizacja. Wydanie repozytorium to 0.7.1 (zobacz [CHANGELOG.md](CHANGELOG.md)). Dodanie skilla to jeden nowy folder w `skills/` i jeden wiersz w tabeli.

## Mody

Mody to wtyczki Claude Code zmieniające interfejs samego Claude. Wymagają wersji Claude Code z obsługą modów i hooków wtyczek i instalują się wyłącznie przez marketplace wtyczek (niżej), nie przez `install.sh`.

| Mod | Co robi | Wersja |
|---|---|---|
| [`mk-progress`](plugins/mk-progress/README.md) | Mod do Claude Code: boczny panel z kartami subagentów na żywo (krab Clawd w kolorze modelu, kroki, czas, tokeny, koszt) i fioletowy pasek postępu zadań nad promptem. | 0.9.6 |

## Claude Code: wtyczki

To repozytorium jest jednym marketplace'em wtyczek Claude Code, `mk-skills`. Każdy skill (`mk-boss`, `mk-prompt`) i każdy mod (`mk-progress`) jest w nim wtyczką, więc instalujesz wszystko albo tylko wybrane. Skille wtyczek wywołuje się jako `/<wtyczka>:<skill>`: `/mk-boss:mk-boss` i `/mk-prompt:mk-prompt`. Skille zainstalowane przez `install.sh` (sekcje niżej) nie mają prefiksu wtyczki: `/mk-boss`, `/mk-prompt`. Dla każdego skilla używaj jednej drogi, nie obu.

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

Flagi: `--harness <claude|codex|antigravity|cursor|all>`, `--skill <nazwa|all>`,
`--dry-run` (nic nie zmienia), `--link` (dowiązanie symboliczne do tego
repozytorium zamiast kopii, więc `git pull` aktualizuje skill), `--force`
(zastąp istniejący folder; bez tego istniejący folder jest pomijany).
Instalator wypisuje, co zrobił, i zapisuje to w `~/.mk-skills/manifest`.
Po instalacji uruchom nową sesję.

### Gdzie trafiają skille i jak je wywołać

| Agent | Folder skilli użytkownika | Źródło | Wywołanie | `mk-boss`: delegowanie w dół | `mk-boss`: konsultacja w górę |
|---|---|---|---|---|---|
| Claude Code | `~/.claude/skills` | potwierdzone ([docs](https://code.claude.com/docs/en/skills)) | `/mk-boss` (`/mk-boss:mk-boss` to forma wtyczki) | przetestowane | przetestowane (narzędzie advisor i `Agent` z mocniejszym modelem; doradca Fable i zakładka Code w aplikacji nieprzetestowane) |
| Codex | `~/.agents/skills` | potwierdzone ([docs](https://learn.chatgpt.com/docs/build-skills)) | `$mk-boss` lub `/skills` (CLI/IDE), `@` w ChatGPT | przetestowane | częściowo (zapasowe `codex exec` potwierdzone; model wywołania `spawn_agent` nieudowodniony) |
| Antigravity | `~/.gemini/config/skills` | potwierdzone ([docs](https://antigravity.google/docs/skills)) | `/mk-boss` (aplikacja i CLI), lub nazwa w wiadomości | przetestowane dla pomocnika flash (CLI) | częściowo (jednorazowe `agy --model ...` potwierdzone; pomocnik `pro` nie był mocniejszym modelem na testowanym koncie) |
| Cursor | `~/.cursor/skills` | potwierdzone ([docs](https://cursor.com/docs/skills)) | wpisz `/` w czacie Agenta i wybierz | nieprzetestowane | częściowo (`model` w Task przyjęty w `cursor-agent`; pomocnik po nazwie tam odrzucony; IDE nieprzetestowane) |

`mk-boss` nigdy nie startuje sam: tylko na Twoją prośbę (zobacz Użycie). `mk-prompt` może też załadować się, gdy wiadomość pasuje do jego opisu.

Wyniki testów z 2026-11-19 (Claude Code 2.1.328, codex-cli 0.170.0, agy 1.5.12,
cursor-agent 2026.11.19) są zapisane w `ladders.toml` i w przewodnikach w
`skills/mk-boss/harness/` (po angielsku).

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

Przy pierwszym użyciu skill czyta `ladders.toml`, znajduje szczebel Twojego
modelu i deleguje tylko do tańszych szczebli. Drabinki są przykładowe:
sprawdź je względem własnej listy modeli i edytuj (sekcja 11 w
[`SKILL.md`](skills/mk-boss/SKILL.md), po angielsku).

#### Konsultacja z mocniejszym modelem (w górę)

Praca idzie tylko w dół drabinki; pytania mogą iść w górę. W określonych
momentach szef pyta najbliższy model nad sobą: o jedną odpowiedź **doradcy**
(kilkaset słów, bez narzędzi) albo o jeden **ekspercki** przegląd tylko do
odczytu (do 40 linii), zachowuje zadanie i sprawdza wynik jak każdą pracę.
Momenty: przed zapisem na produkcji lub krokiem nie do cofnięcia; plan
migracji, danych lub bezpieczeństwa; ta sama usterka po dwóch własnych próbach;
kosztowna do odwrócenia decyzja projektowa; subagent, który nie przeszedł
jedynej poprawki; jedna krytyka całości po wieloetapowym zadaniu. Budżet: trzy
wywołania w górę na etap, w tym jeden ekspert. Szczebel z `consent = true` w
`ladders.toml` wymaga Twojej zgody przed pierwszym wywołaniem. Powiedz „doradca”,
"advisor" albo „zapytaj mocniejszy model”, żeby poprosić o to wprost.

W Claude Code możesz włączyć wbudowanego doradcę: `/advisor opus`, ustawienie
`advisorModel` albo `claude --advisor opus`. Bez niego skill używa narzędzia
`Agent` z następnym modelem w górę, więc działa tak i tak. Inni agenci używają
mechanizmów z `ladders.toml` (`[<agent>.up]`).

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
orkiestry `mk-boss`. Skrypt buduje listę ze zmiennej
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
  `ladders.toml` z własną listą modeli.
- **Nie znajduje pomocników w Antigravity/Cursorze.** Sprawdź, czy pliki są w
  `~/.gemini/config/agents/` / `~/.cursor/agents/`.
- **Czy to bezpieczne?** Skrypty piszą tylko do folderów powyżej i
  `~/.mk-skills`; skille to zwykły tekst. Zobacz [SECURITY.md](SECURITY.md).

## Współpraca, licencja

[CONTRIBUTING.md](CONTRIBUTING.md) · [CHANGELOG.md](CHANGELOG.md) · MIT, zobacz [LICENSE](LICENSE).
