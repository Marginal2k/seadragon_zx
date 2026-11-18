# Sea Dragon (ZX Spectrum 48K/128K)

Исходные коды игры **Sea Dragon** (2010, Андрей Жиглов / Andrew Zhiglov) — горизонтальный
скролл-шутер про подводную лодку для ZX Spectrum с поддержкой бипера, AY, TurboSound и General Sound.

Код приведён в порядок, сборка переведена на современный sjasmplus и Python, ресурсы вынесены в
редактируемые форматы, загрузчики переписаны на ассемблере.

Состояние, побайтно воспроизводящее авторский релиз 2010 года ([zxart.ee/prod/164984](https://zxart.ee/prod/164984)),
сохранено под тегом **`release-2010`** (`git checkout release-2010`, затем `python build.py --verify`).

*English summary below.*

## Авторы

Код: Andrew Zhiglov · графика: Andrew Zhiglov, Никита Зимин (загрузочный экран) ·
музыка: D.J. Serg, Davos, Kollaps, Lav, Nik-O, Shiru, moroz1999, Дмитрий Тищенко ·
звуковые эффекты: Andrew Zhiglov, Shiru, moroz1999 · тестирование: moroz1999.
Сторонний код: PT3-плеер (Sage), AYFX-плеер (Shiru), Beepola-плеер, драйвер K-mouse,
распаковщик ZX0 (Einar Saukas & Urusergi), эффект проявления экрана «волна» из коллекции zx-reveal-effects.

## Что нового относительно релиза 2010 года

* **Загрузчик на ассемблере** (диск и лента) вместо BASIC: синий экран с названием, картинка
  проявляется волной в случайном направлении, внизу — индикатор загрузки.
* **Определение железа**: 128K (→ AY) и General Sound. При наличии GS сэмплы закачиваются
  без вопросов, без GS шаг пропускается. В меню предлагаются только реально доступные устройства,
  по умолчанию выбирается лучшее (GS → AY → бипер). На 48K — только бипер.
* **TurboSound**: музыка на втором AY, эффекты на первом (поддержка была у автора; выбор чипа
  теперь защищён от прерываний).
* Упаковка **ZX0** вместо MegaLZ.

## Сборка

Нужно: Python 3.8+, [sjasmplus](https://github.com/z00m128/sjasmplus) 1.20+ (в `PATH`,
в `C:\sjasmplus\` или в переменной `SJASMPLUS`), упаковщик ZX0 (`tools/bin/zx0.exe` или `zx0` в `PATH`).
На Linux/macOS `zx0.exe` запускается через wine, если нет «родного» `zx0`.

```bash
python build.py
```

| Результат | Что это |
|---|---|
| `build/SeaDragon.trd` | диск TR-DOS, запуск `RUN "SEADRAG"` |
| `build/SeaDragon.tap` | лента без данных General Sound |
| `build/SeaDragon_GS.tap` | лента с данными GS (для эмуляторов и esxDOS; без GS они просто читаются) |

Ключи: `--lang xx` — тексты из `src/lang/xx/`, `--full-disk` — полный 640K TRD,
`--clean` — удалить `build/`, `-D NAME` — дополнительный define для sjasmplus.

Первая сборка идёт несколько минут (оптимальное сжатие сэмплов GS); результаты упаковки
кэшируются в `build/cache/`, повторные сборки занимают секунды.
Вспомогательные файлы: `build/SeaDragon.lst`, `.sym`, `sjasmplus.log`, `SeaDragon.sna`
(снапшот для быстрой отладки).

## Структура

```
build.py              сборка: ресурсы -> sjasmplus -> образы TRD/TAP
src/                  исходники Z80 (UTF-8)
  SeaDragon.asm         главный файл: карта памяти, страницы, выходные бинарники, загрузчики
  Constants.asm, Macros.asm
  core/                 инициализация (в т.ч. определение устройств), цикл, прерывания, демо, финал
  world/                ландшафт, объекты, подлодка
  gfx/                  спрайты, тайлы, буферы, скроллинг, шрифт
  ui/                   меню, интерфейс
  input/                управление, раскладки клавиш, читы
  sound/                диспетчер звука, таблицы музыки и эффектов (AY / бипер / GS)
  data/                 подключение бинарных ресурсов (спрайты, тайлы, карта, демо)
  gsloader/             закачка модуля и сэмплов в General Sound (работает до старта игры)
  loader/               загрузчик: Loader.asm, DetectGS.asm, WaveReveal.asm
  lib/                  сторонние библиотеки: PT3/AYFX/Beepola-плееры, ZX0, K-mouse
  lang/en/              все игровые тексты и финальные титры
assets/               ресурсы в редактируемом виде, см. assets/README.md
platform/             всё, что зависит от носителя
  trdos/                boot.bas (одна строка BASIC) + раскладка диска disk.txt
  tape/                 boot.bas + раскладка ленты tape.txt
tools/                trd.py, tzx.py (TAP/TZX), zxbasic.py (токенизатор BASIC), gfx.py, bin/ (zx0)
docs/original/        документы автора (readme, история версий, todo), в UTF-8
```

### Файлы и память

| Файл | Адрес | Страница 7FFD | Содержимое |
|---|---|---|---|
| `sd_main` | #6000–#FED4 | 0 | основной код и данные, вход `Start` (#BDC0) |
| `sd_p3` | #C000 | 3 | AY-музыка (PT3) |
| `sd_p1` | #C000 | 1 | AY-эффекты, скроллинг финальных титров |
| `sd_p4` | #C000 | 4 | финальные экраны, титры (`core/Finale.asm`) |
| `sd_p6` | #C000 | 6 | AY-мелодия финала |
| `sd_scr` | — | — | загрузочная картинка |
| `sd_gs` | #6270 | — | закачка в General Sound + план закачки |
| `sdm01_0`, `sds01_0`… | #6700 | — | части модуля/сэмплов GS: до 16000 байт, дельта + ZX0 |

Во время загрузки загрузчик сидит в #B000–#BFFF (внутри будущего `sd_main`), картинка для
проявления — в #8000. Последний 4K-кусок `sd_main` (#B000–#BFFF) догружает маленькая заглушка,
скопированная в #5F00; она же записывает в игру результат определения GS (`AvailableDevices`).

## Дисковый слой и портирование

Сама игра с носителем не работает: всё загружает загрузчик (`src/loader/Loader.asm`), который
собирается в трёх вариантах — TR-DOS (ищет файлы по имени в каталоге, поэтому на диске могут быть
и другие программы), лента и лента с данными GS (блоки без заголовков, нарезанные по 4 КБ).
Раскладка носителя описана в `platform/*/disk.txt` / `tape.txt`; адреса в раскладке и в `boot.bas`
берутся из таблицы символов (`{LOADER_ORG}` и т. п.).

Новый носитель (+3DOS, MB-02, divMMC/esxDOS…) = вариант `LoadFile`/`LoadMain` в `Loader.asm`
(чтение файла целиком или кусками с вызовом `ProgressAdd`), `platform/<имя>/` с раскладкой и
функция упаковки в `build.py` по образцу `pack_trd()`/`pack_tape()`.

## Локализация

* Все тексты игры — в `src/lang/en/` (меню, сообщения, ранги, титры `Titles.txt`). Для перевода
  скопируйте каталог в `src/lang/<код>/` и соберите с `--lang <код>`.
* Строки лежат в фиксированных местах памяти (часть — в промежутках между выровненными таблицами),
  поэтому при удлинении строк сборка может упасть на `assert` о перекрытии — тогда строки нужно
  переносить; позиции на экране задаются макросом `MacroDWAddressScreen`.
* Шрифт `assets/fonts/main.png` — 96 символов (коды 32–127), но в основную память игры попадают только
  первые 64 (коды 32–95, без строчных; см. `gfx/Font.asm`), полный шрифт — у титров и загрузчика.
  Для кириллицы нужно занять под неё коды и перерисовать глифы.
* Надписи загрузчика — в конце `src/loader/Loader.asm`.

## Ресурсы

См. [assets/README.md](assets/README.md): спрайты, тайлы и шрифт — PNG (1 пиксель = 1 пиксель Спектрума),
карта уровня — текст, экраны — стандартные `.scr`, музыка — `.pt3`, эффекты AY — `.afb`,
General Sound — `.mod`/`.raw` (план закачки генерируется сборкой; параметры сэмплов — в
`src/gsloader/gsloader_*.asm`, порядок там должен совпадать с именами файлов).

## Отличия от исходного архива r303

* Перекодировка в UTF-8, раскладка по каталогам, расширение `.asm`; сборка — sjasmplus 1.2x
  (параметры макросов переименованы в `p_*`) и Python.
* Ресурсы извлечены с рабочего диска автора (сборка больше не зависит от него).
* Удалены: редактор уровней, запись демо, альтернативные PT3-плееры, неиспользуемые шрифты и музыка,
  утилиты на C# (заменены Python), настройки UEStudio.

Оригинальный архив сохранён в первом коммите истории.

---

## English summary

Source code of **Sea Dragon**, a ZX Spectrum submarine shoot'em-up (2010, Andrew Zhiglov),
restructured for maintenance, localization and porting. `python build.py` builds `build/SeaDragon.trd`,
`SeaDragon.tap` and `SeaDragon_GS.tap`. Requirements: Python 3.8+, sjasmplus 1.20+, the ZX0 packer.
The machine-code loader detects 128K and General Sound, uploads the GS samples when present, reveals the
loading screen with a wave and shows a progress bar; the menu offers only the sound devices the machine has.
The byte-exact rebuild of the 2010 release is kept at the git tag `release-2010`.
Game texts live in `src/lang/<lang>/`, graphics are PNG/text in `assets/`, everything media-specific lives in
`platform/` and `src/loader/`.
