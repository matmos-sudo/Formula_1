# Formula 1 – ELT projekt v PostgreSQL a DBT

ELT projekt nad historickými dátami majstrovstiev sveta Formuly 1 z rokov
1950–2024. CSV súbory sú načítané do PostgreSQL, v DBT sú z nich vytvorené
staging view a dimenzie dimenzionálneho modelu. Projekt je v aktuálnej verzii
rozpracovaný po vrstvu `gold` obsahujúcu dimenzie.

## Stav projektu

| Vrstva | Stav |
|---|---|
| `bronze` – načítanie 14 CSV cez `\copy` | hotové |
| `silver` – 14 staging view | hotové |
| `gold` – 6 dimenzií | hotové |
| faktová tabuľka `fact_race_results` | návrh v kapitolách 2 a 3, zatiaľ nie je v repozitári |
| reporting a vizualizácie | zatiaľ nie sú v repozitári |

## Obsah

1. Úvod a popis zdrojových dát
2. Návrh dimenzionálneho modelu
3. ELT proces pomocou DBT
4. Vizualizácie dát
5. Autori

---

## 1. Úvod a popis zdrojových dát

### 1.1 Téma, výber datasetu a účel analýzy

Témou projektu je analytika histórie Formuly 1 od prvého ročníka majstrovstiev
sveta v roku 1950 po sezónu 2024. Dataset obsahuje 14 vzájomne prepojených CSV
súborov v štruktúre Ergast / Kaggle Formula 1 World Championship. Ide o reálne
športové výsledky, nie o syntetické dáta. Vstupné súbory sú súčasťou repozitára
v priečinku `ingestion/data/`; ich počty riadkov, veľkosti a kontrolné súčty
SHA-256 sú v `ingestion/source_manifest.csv`.

Dataset sme vybrali preto, lebo spája číselníky, kalendár udalostí, výsledkové
záznamy, časy kôl, zastávky v boxoch a priebežné poradie šampionátu. Dáta
pokrývajú 75 sezón, 1 125 pretekov, 77 okruhov v 35 krajinách, 861 jazdcov,
212 konštruktérov a 139 stavov výsledku. Celkovo majú 701 433 riadkov a približne
21 MB.

Podporovaný biznis proces je **vyhodnotenie výsledku pretekov a výkonnosti
jazdca, konštruktéra a okruhu počas sezóny**. Analytické otázky zahŕňajú:

- bodový vývoj jazdcov a tímov v priebehu sezóny,
- vzťah štartovej pozície k umiestneniu a bodovému zisku,
- podiel neukončených výsledkov a jeho vývoj v čase,
- najčastejšie okruhy a krajiny v kalendári,
- trvanie zastávok v boxoch od roku 2011,
- rozdiely medzi hlavnými pretekmi, kvalifikáciami, kolami a šprintmi.

Analýza je primárne zameraná na hlavné preteky (`results`). Ostatné zdroje sú
načítané a stagingovo očistené pre ďalšie rozšírenie modelu.

### 1.2 Typy údajov a kvalitatívne zistenia

Zdrojové CSV obsahujú textové identifikátory a názvy, dátumy, časy, celé čísla,
desatinné čísla a chýbajúce hodnoty zapísané ako `\N`. Pri importe sa `\N` mení
na SQL `NULL`. Medzi hlavné zistenia patria:

- **Chýbajúce hodnoty sú vecné.** Staršie preteky nemajú čas štartu ani časy
  tréningov, historickí jazdci nemajú skratku ani trvalé číslo a neklasifikovaní
  nejazdili celú vzdialenosť. Hodnoty sa preto nedopĺňajú odhadom.
- **Viacnásobné záznamy jazdca v pretekoch nie sú obyčajné duplicity.**
  V `results` je 26 759 záznamov, ale 26 668 unikátnych dvojíc pretek–jazdec.
  Ide o 85 skupín (79 dvojíc a 6 trojíc), teda 91 záznamov navyše, v 42 pretekoch
  rokov 1950–1978. Záznamy majú rôzne `resultId`, často iný konštruktér, počet
  kôl alebo stav a v piatich prípadoch nesú body. Preto sa nezlučujú.
- **Rôzne časové pokrytie zdrojov.** Kvalifikácie začínajú rokom 1994, časy kôl
  rokom 1996, zastávky rokom 2011 a šprinty rokom 2021. Prázdne stĺpce
  v starších rokoch znamenajú, že sa údaj vtedy nesledoval.
- **Body vyžadujú desatinný typ.** Historické pravidlá pripúšťajú polovičné
  a tretinové hodnoty (napr. 0,5; 1,33; 1,5).
- **`positionText` a `position` majú odlišný význam.** `positionText` obsahuje
  číslo aj písmenový stav (`R`, `D`, `W`, `F`), `positionOrder` je poradie použité
  na triedenie výsledkov.

### 1.3 ERD pôvodnej dátovej štruktúry

![ERD pôvodnej dátovej štruktúry](diagrams/erd_zdroj.png)

Diagram je vytvorený v MySQL Workbench. V CSV nie sú fyzicky vynútené cudzie
kľúče; v diagrame ide o logické vzťahy odvodené z dát. Všetkých 14 zdrojových
tabuliek je načítaných do schémy `bronze`.

### 1.4 Katalóg zdrojových tabuliek

| Tabuľka | Riadky | Stĺpce | Kľúč / zrno | Obsah a význam |
|---|---:|---:|---|---|
| `circuits` | 77 | 9 | `circuitId` | okruhy, lokality, krajiny, GPS súradnice |
| `constructors` | 212 | 5 | `constructorId` | tímy, názov a národnosť |
| `drivers` | 861 | 9 | `driverId` | jazdci, skratka, číslo, dátum narodenia |
| `status` | 139 | 2 | `statusId` | číselník stavov výsledku (Finished, Engine, Accident…) |
| `seasons` | 75 | 2 | `year` | zoznam sezón 1950–2024 |
| `races` | 1 125 | 18 | `raceId` | kalendár Grand Prix a časy jednotlivých session |
| `results` | 26 759 | 18 | `resultId` | hlavné výsledky pretekov, body, kolá, najrýchlejšie kolo |
| `qualifying` | 10 494 | 9 | `qualifyId` | kvalifikačné poradie a časy Q1–Q3 |
| `lap_times` | 589 081 | 6 | `raceId`, `driverId`, `lap` | časy jednotlivých kôl |
| `pit_stops` | 11 371 | 7 | `raceId`, `driverId`, `stop` | zastávky v boxoch od roku 2011 |
| `driver_standings` | 34 863 | 7 | `driverStandingsId` | priebežné poradie a body jazdcov |
| `constructor_standings` | 13 391 | 7 | `constructorStandingsId` | priebežné poradie a body tímov |
| `constructor_results` | 12 625 | 5 | `constructorResultsId` | súhrnné body tímu za preteky |
| `sprint_results` | 360 | 16 | `resultId` | výsledky šprintov od roku 2021 |

Vzťahy medzi tabuľkami:

- `races` patrí ku `seasons.year` a `circuits.circuitId`.
- `results` patrí k pretekom, jazdcovi, konštruktérovi a stavu.
- `qualifying`, `lap_times`, `pit_stops`, `driver_standings`,
  `constructor_standings`, `constructor_results` a `sprint_results` sa napájajú
  na `races`, jazdcov prípadne konštruktérov.
- `sprint_results` má rovnaké typy väzieb ako `results`, ale predstavuje
  samostatnú tabuľku s vlastným rozsahom `resultId`.

---

## 2. Návrh dimenzionálneho modelu

### 2.1 Schéma modelu

Model je navrhnutý ako **hviezdicová schéma so snehovou vločkou**: faktová
tabuľka je v strede a priamo sa napája na hlavné dimenzie. Dimenzia `dim_race`
je normalizovaná na poddimenzije `dim_circuit` a `dim_date`, preto má model
snehovú vetvu. Všetky kľúče sú prirodzené číselné identifikátory; dátumový kľúč
`date_key` má formát `YYYYMMDD` a je typu `INT`.

![Dimenzionálny model](diagrams/dim_model.png)

Diagram zobrazuje hlavné kľúče a atribúty. V DBT modeloch sú navyše pomocné
a popisné stĺpce (napr. `driver_ref`, `forename`, `surname`, `source_url`).
Faktová tabuľka je v diagrame navrhnutá vrátane okenných stĺpcov; v aktuálnej
verzii repozitára ešte nie je implementovaná.

### 2.2 Dimenzie

| Dimenzia | SCD typ | Primárny kľúč | Hlavné údaje | Vzťah k faktu | Riadky |
|---|---|---|---|---|---:|
| `dim_date` | 0 | `date_key` (`INT`, YYYYMMDD) | `full_date`, rok, kvartál, mesiac, deň, pracovný deň | 1 : N cez `race_date_key` | 27 394 |
| `dim_driver` | 1 | `driver_id` | meno, skratka, číslo, dátum narodenia, národnosť | 1 : N cez `driver_id` | 861 |
| `dim_constructor` | 1 | `constructor_id` | názov, národnosť | 1 : N cez `constructor_id` | 212 |
| `dim_status` | 0 | `status_id` | názov stavu | 1 : N cez `status_id` | 139 |
| `dim_race` | 1 | `race_id` | sezóna, kolo, názov, dátum a čas, príznak šprintu | 1 : N cez `race_id`; obsahuje `circuit_id` a `race_date_key` | 1 125 |
| `dim_circuit` | 1 | `circuit_id` | názov, lokalita, krajina, GPS súradnice | 1 : N na `dim_race` cez `circuit_id` | 77 |

SCD typ 0 je použitý pre nemenné číselníky (`dim_date`, `dim_status`).
Ostatné dimenzie sú typu 1 – pri zmene atribútu sa prepíše aktuálna hodnota.
Zdroj je statický historický snapshot bez histórie zmien, preto typ 2 ani 3
nie je implementovaný.

### 2.3 Faktová tabuľka – návrh

- **Zrno:** jeden riadok = jeden výsledkový záznam `stg_results.result_id`.
- **Primárny kľúč:** `result_id`.
- **Cudzie kľúče:** `race_id` → `dim_race`, `race_date_key` → `dim_date`,
  `driver_id` → `dim_driver`, `constructor_id` → `dim_constructor`,
  `status_id` → `dim_status`.
- **Hlavné metriky:** `points`, `finish_position`, `grid_position`, `laps`,
  `fastest_lap_rank`, `pit_stop_count`, `total_pit_stop_ms`, `avg_pit_stop_ms`,
  `is_classified`, `is_finished`.
- **Počet riadkov po načítaní:** 26 759; súčet bodov 53 187,05.
- **Deduplikácia:** obranný `ROW_NUMBER()` podľa `result_id`. Historické
  viacnásobné záznamy rovnakého jazdca v pretekoch sa nezlučujú, pretože nesú
  samostatné výsledky a body.
- **Pit stopy:** pred joinom sa agregujú na zrno pretek–jazdec, aby join
  neznásobil fakt. Zdroj pit stopov pokrýva roky 2011–2024; pre staršie preteky
  sú pit metriky `NULL`. V rokoch 2011+ má jazdec bez zastávky nulový počet
  a nulový súčet, priemerné trvanie zostáva `NULL`.

#### Okenné funkcie

Faktová tabuľka má obsahovať vypočítané stĺpce vytvorené okennými funkciami:

```sql
ROW_NUMBER() OVER (
    PARTITION BY season_year, driver_id
    ORDER BY round_number, race_id, result_id
) AS driver_entry_sequence,

SUM(points) OVER (
    PARTITION BY season_year, driver_id
    ORDER BY round_number, race_id, result_id
    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
) AS season_points_running,

LAG(points) OVER (
    PARTITION BY season_year, driver_id
    ORDER BY round_number, race_id, result_id
) AS points_previous_entry,

COUNT(*) OVER (
    PARTITION BY race_id, driver_id
) AS driver_race_entry_count
```

`season_points_running` je súčet bodov z hlavných pretekov v priebehu sezóny,
nie oficiálne poradie majstrovstiev sveta – oficiálne poradie zahŕňa aj body
zo šprintov a historické pravidlá škrtania výsledkov.

---

## 3. ELT proces pomocou DBT

### 3.1 Architektúra

```text
CSV (ingestion/data)
        │
        ▼  ingestion/1_ingestion.sql – \copy
PostgreSQL schéma bronze
        │
        ▼  dbt staging – view
PostgreSQL schéma silver
        │
        ▼  dbt marts – table
PostgreSQL schéma gold (dimenzie)
```

Vrstvy sú v `dbt_project.yml` nastavené takto:

```yaml
models:
  f1_elt_dbt:
    staging:
      +materialized: view
      +schema: silver
    marts:
      +materialized: table
      +schema: gold
```

Makro `macros/generate_schema_name.sql` zabezpečuje, že sa použijú presné názvy
schém `silver` a `gold`.

### 3.2 Extract a Load

Extract a Load zabezpečuje `ingestion/1_ingestion.sql`, ktorý sa spúšťa cez
`psql`. Skript:

1. vytvorí databázu `f1_elt_dbt`, ak ešte neexistuje,
2. pripojí sa na ňu príkazom `\c`,
3. vytvorí schému `bronze` a 14 tabuliek so stĺpcami typu `TEXT`,
4. doplní auditné stĺpce `_source_file_` a `_loaded_at_`,
5. v transakcii vyprázdni tabuľky a naplní ich cez `\COPY`,
6. na konci vypíše počty riadkov všetkých tabuliek.

Skript je idempotentný – možno ho opakovane spúšťať. Hlavný príkaz importu má
tvar:

```sql
\COPY bronze.results ("resultId", "raceId", "driverId", ..., "statusId")
FROM 'ingestion/data/results.csv'
WITH (FORMAT CSV, HEADER TRUE, NULL '\N', ENCODING 'UTF8');
```

Spustenie z koreňa projektu:

```powershell
psql -U postgres -h localhost -p 5432 -d postgres -f ingestion/1_ingestion.sql
```

Po načítaní je v bronze vrstve 14 tabuliek a 701 433 riadkov.

### 3.3 Transform – staging (silver)

Staging modely sú v `models/staging/`. Každý model číta jednu tabuľku zo zdroja
`bronze`, orezáva textové hodnoty, pretypuje stĺpce a mení názvy na `snake_case`.
Chýbajúce hodnoty sú už v bronze uložené ako `NULL`, preto sa používa
`TRIM(...)` a `::INT`, `::NUMERIC`, `::DATE`, `::TIME`.

Ukážka `stg_results`:

```sql
SELECT
    "resultId"::INT AS result_id,
    "raceId"::INT AS race_id,
    "driverId"::INT AS driver_id,
    "constructorId"::INT AS constructor_id,
    TRIM("grid")::INT AS grid_position,
    TRIM("position")::INT AS finish_position,
    TRIM("positionText") AS position_text,
    TRIM("positionOrder")::INT AS position_order,
    TRIM("points")::NUMERIC(6, 2) AS points,
    TRIM("laps")::INT AS laps,
    TRIM("fastestLapSpeed")::NUMERIC(7, 3) AS fastest_lap_speed_kph,
    "statusId"::INT AS status_id,
    (TRIM("positionText") ~ '^[0-9]+$') AS is_classified
FROM {{ source('bronze', 'results') }}
```

Zoznam staging modelov:

```text
stg_circuits.sql                  stg_lap_times.sql
stg_constructors.sql              stg_pit_stops.sql
stg_drivers.sql                   stg_qualifying.sql
stg_status.sql                    stg_races.sql
stg_seasons.sql                   stg_results.sql
stg_constructor_results.sql       stg_sprint_results.sql
stg_constructor_standings.sql     stg_driver_standings.sql
```

V silver vrstve je 14 view, ktoré zodpovedajú 14 bronzovým tabuľkám.

### 3.4 Transform – dimenzie (gold)

Dimenzie sú v `models/marts/`. Sú materializované ako tabuľky a používajú
prirodzené kľúče, nie hashované surrogátne kľúče.

Ukážka `dim_driver`:

```sql
SELECT
    driver_id,
    driver_ref,
    CONCAT_WS(' ', forename, surname) AS driver_name,
    forename,
    surname,
    driver_code,
    permanent_number,
    date_of_birth,
    nationality,
    source_url
FROM {{ ref('stg_drivers') }}
```

Ukážka `dim_race`, ktorá nesie kľúče na `dim_circuit` a `dim_date`:

```sql
SELECT
    race_id,
    season_year,
    round_number,
    race_name,
    circuit_id,
    race_date,
    TO_CHAR(race_date, 'YYYYMMDD')::INT AS race_date_key,
    race_time,
    has_sprint,
    sprint_date,
    sprint_time,
    source_url
FROM {{ ref('stg_races') }}
```

`dim_date` generuje kalendár od 1. 1. 1950 do 31. 12. 2024 pomocou
`GENERATE_SERIES`. Výsledkom je 27 394 riadkov.

### 3.5 Spustenie projektu a overenie

Predpoklady: Python 3.10+, PostgreSQL, `psql` v `PATH`.

```powershell
cd Formula_1
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
Copy-Item profiles.yml.example profiles.yml

psql -U postgres -h localhost -p 5432 -d postgres -f ingestion/1_ingestion.sql

dbt debug --profiles-dir .
dbt build --profiles-dir .
```

DBT profil číta premenné prostredia `F1_PG_HOST`, `F1_PG_PORT`, `F1_PG_USER`,
`F1_PG_PASSWORD` a `F1_PG_DATABASE`. Súbor `profiles.yml` je v `.gitignore`
a neukladá sa do repozitára.

Overený výsledok `dbt build` nad PostgreSQL 16.2 a DBT 1.12.8:

```text
Finished running 6 table models, 14 view models
Done. PASS=20 WARN=0 ERROR=0
```

Počty riadkov v gold vrstve:

| Objekt | Riadky |
|---|---:|
| `dim_date` | 27 394 |
| `dim_circuit` | 77 |
| `dim_constructor` | 212 |
| `dim_driver` | 861 |
| `dim_race` | 1 125 |
| `dim_status` | 139 |

### 3.6 Štruktúra repozitára

```text
Formula_1/
├── .gitignore
├── README.md
├── dbt_project.yml
├── profiles.yml.example
├── requirements.txt
├── diagrams/
│   ├── erd_zdroj.png
│   └── dim_model.png
├── ingestion/
│   ├── 1_ingestion.sql
│   ├── source_manifest.csv
│   └── data/                     14 zdrojových CSV
├── macros/
│   └── generate_schema_name.sql
└── models/
    ├── sources.yml
    ├── staging/                  14 staging modelov
    └── marts/                    6 dimenzií
```

---

## 4. Vizualizácie dát

Súčasťou aktuálnej verzie repozitára nie sú reporting view ani vizualizácie.
Kapitola bude doplnená po implementácii faktovej a reporting vrstvy; vizualizácie
budú vytvorené z pgAdmin Query Tool nad reporting view v schéme `reporting`.

---

## 5. Autori

- Matus Mosat
