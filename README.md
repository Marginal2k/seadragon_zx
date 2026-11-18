# Sea Dragon (ZX Spectrum 128K)

Исходные коды игры **Sea Dragon** (2010, Андрей Жиглов / Andrew Zhiglov) — горизонтальный
скролл-шутер про подводную лодку для ZX Spectrum 128K с поддержкой AY, бипера и General Sound.

Код приведён в порядок, сборка переведена на современный sjasmplus и Python, ресурсы вынесены в
редактируемые форматы. Режим `--verify` собирает образы диска и ленты, **побайтно идентичные
авторскому релизу 2010 года** ([zxart.ee/prod/164984](https://zxart.ee/prod/164984)).

*English summary below.*

## Авторы

Код: Andrew Zhiglov · графика: Andrew Zhiglov, Никита Зимин (загрузочный экран) ·
музыка: D.J. Serg, Davos, Kollaps, Lav, Nik-O, Shiru, moroz1999, Дмитрий Тищенко ·
звуковые эффекты: Andrew Zhiglov, Shiru, moroz1999 · тестирование: moroz1999.
Сторонний код: PT3-плеер (Sage), AYFX-плеер (Shiru), Beepola-плеер, драйвер K-mouse,
распаковщики MegaLZ и ZX0 (Einar Saukas & Urusergi).

## Сборка

Нужно: Python 3.8+, [sjasmplus](https://github.com/z00m128/sjasmplus) 1.20+ (в `PATH`,
в `C:\sjasmplus\` или в переменной `SJASMPLUS`), упаковщик ZX0 (`tools/bin/zx0.exe` или `zx0` в `PATH`).
На Linux/macOS `.exe` из `tools/bin` запускаются через wine, если нет «родных» `zx0`/`megalz`.

```bash
python build.py
```

```bash
python build.py --verify
```

| Команда | Результат |
|---|---|
| `python build.py` | `build/SeaDragon.trd`, `.tzx`, `.tap` — упаковка ZX0 |
| `python build.py --verify` | профиль релиза: MegaLZ + «мусор» в неиспользуемых дырках памяти, сверка sha256 с релизом 2010 года |
| `python build.py --packer megalz` | MegaLZ вместо ZX0 |
| `python build.py --lang xx` | тексты из `src/lang/xx/` |
| `python build.py --full-disk` | полный 640K TRD вместо обрезанного по последнему файлу |
| `python build.py --clean` | удалить `build/` |

Первая сборка с ZX0 идёт несколько минут (оптимальное сжатие сэмплов GS); результаты упаковки
кэшируются в `build/cache/`, повторные сборки занимают секунды.
Вспомогательные файлы сборки: `build/SeaDragon.lst`, `.sym`, `sjasmplus.log`, `SeaDragon.sna`
(снапшот для быстрой отладки, без загрузки с диска).

## Структура

```
build.py              сборка: ресурсы -> sjasmplus -> образы TRD/TZX/TAP -> сверка
src/                  исходники Z80 (UTF-8)
  SeaDragon.asm         главный файл: карта памяти, страницы, выходные бинарники
  Constants.asm, Macros.asm
  core/                 инициализация, игровой цикл, прерывания, сервис, демо, финал
  world/                ландшафт, объекты, подлодка
  gfx/                  спрайты, тайлы, буферы, скроллинг, шрифт
  ui/                   меню, интерфейс
  input/                управление, раскладки клавиш, читы
  sound/                диспетчер звука, таблицы музыки и эффектов (AY / бипер / GS)
  data/                 подключение бинарных ресурсов (спрайты, тайлы, карта, демо)
  gsloader/             загрузчик сэмплов в General Sound (запускается из BASIC при старте)
  lib/                  сторонние библиотеки: PT3/AYFX/Beepola-плееры, распаковщики, K-mouse
  lang/en/              все игровые тексты и финальные титры
  legacy/GapFill.asm    содержимое дырок памяти релиза (только для --verify)
assets/               ресурсы в редактируемом виде, см. assets/README.md
platform/             «дисковый слой»: всё, что зависит от носителя
  trdos/                BASIC-загрузчики (текст) + раскладка диска disk.txt
  tape/                 BASIC-загрузчики для ленты + раскладка tape.txt
tools/                trd.py, tzx.py, zxbasic.py (токенизатор BASIC), gfx.py (графика), bin/ (упаковщики)
reference/            контрольные суммы релиза 2010 года
docs/original/        документы автора (readme, история версий, todo), перекодированы в UTF-8
```

### Память и страницы

| Файл | Адрес | Страница 7FFD | Содержимое |
|---|---|---|---|
| `seadrag8` | #6000–#FFFF | 0 | основной код и данные |
| `seadrag4` | #C000 | 3 | AY-музыка (PT3) |
| `seadrag5` | #C000 | 1 | AY-эффекты, скроллинг финальных титров |
| `seadrag6` | #C000 | 4 | финальные экраны, титры (`core/Finale.asm`) |
| `seadrag7` | #C000 | 6 | AY-мелодия финала |
| `seadrag2` | #6270 | — | загрузчик General Sound, работает до загрузки игры |

Точка входа — `Start` (#BDC0), вызывается BASIC-загрузчиком (`RANDOMIZE USR 48576`).

## Дисковый слой и портирование

Сама игра с диском/лентой не работает: всё загружается BASIC-загрузчиком до старта.
Поэтому всё, что зависит от носителя, лежит в `platform/`:

* `platform/trdos/boot.bas`, `boot_gs.bas` — загрузчики (обычный текст BASIC, токенизируются при сборке
  `tools/zxbasic.py`; команды TR-DOS записаны как `RANDOMIZE USR 15619: REM : LOAD ...`);
* `platform/trdos/disk.txt` — порядок файлов на диске, адреса загрузки и источники;
* `platform/tape/` — то же для ленты (стандартные блоки ROM, паузы, текстовая метка «SIDE B»).

Чтобы добавить новый носитель (+3DOS, MB-02, divMMC/esxDOS…), достаточно сделать `platform/<имя>/`
с загрузчиками и раскладкой и добавить в `build.py` функцию упаковки по образцу `pack_trd()`/`pack_tape()`.
Загрузчик должен: загрузить `seadrag4…7` в страницы 3, 1, 4, 6 по адресу #C000, `seadrag8` — в #6000
при включённой странице 0, и перейти на #BDC0. Для General Sound — загрузить `seadrag2` в #6270,
вызвать его инициализацию и по очереди каждую часть сэмпла в #6590 (см. `boot_gs.bas`).

## Локализация

* Все тексты игры — в `src/lang/en/` (меню, сообщения, ранги, титры `Titles.txt`). Для перевода
  скопируйте каталог в `src/lang/<код>/` и соберите с `--lang <код>`.
* Строки лежат в фиксированных местах памяти (часть — в промежутках между выровненными таблицами),
  поэтому при удлинении строк сборка может упасть на `assert` о перекрытии — тогда строки нужно
  переносить; позиции на экране заданы макросом `MacroDWAddressScreen`.
* Шрифт `assets/fonts/main.png` — 96 символов (коды 32–127), но в основную память попадают только
  первые 64 (коды 32–95, т. е. без строчных букв; см. `gfx/Font.asm`), полный шрифт — только для титров.
  Для кириллицы нужно занять под неё коды и перерисовать глифы.
* Надписи BASIC-загрузчиков («PRESS ANY KEY TO LOAD GENERAL SOUND», «REWIND TAPE ON SIDE B») — в `platform/`.

## Ресурсы

См. [assets/README.md](assets/README.md): спрайты, тайлы и шрифт — PNG (1 пиксель = 1 пиксель Спектрума),
карта уровня — текст, экраны — стандартные `.scr`, музыка — `.pt3`, эффекты AY — `.afb`,
General Sound — `.mod`/`.raw` (делятся на части по 30000 байт, дельта-кодируются и сжимаются при сборке;
число частей должно совпадать с DATA в `boot_gs.bas` — сборка это проверяет).

## Отличия от исходного архива r303

* Перекодировка в UTF-8, раскладка по каталогам, расширение `.asm`.
* Сборка — sjasmplus 1.2x (параметры макросов переименованы в `p_*`: новый sjasmplus подставляет их
  и внутри составных имён), вывод `SAVEBIN` вместо `SAVETRD`; образы собирает Python.
* Ресурсы извлечены с рабочего диска автора `SeaDragon.trd` (сборка больше не зависит от него).
* Удалены: редактор уровней, запись демо, альтернативные PT3-плееры, неиспользуемые шрифты и музыка,
  утилиты на C# (заменены Python), настройки UEStudio.
* По умолчанию используется ZX0 вместо MegaLZ.

Оригинальный архив сохранён в первом коммите истории.

---

## English summary

Source code of **Sea Dragon**, a ZX Spectrum 128K submarine shoot'em-up (2010, Andrew Zhiglov),
restructured for maintenance, localization and porting. `python build.py` builds `build/SeaDragon.trd`,
`.tzx` and `.tap` (ZX0-packed); `python build.py --verify` builds the release profile (MegaLZ) and checks
that both images are byte-identical to the original 2010 release. Requirements: Python 3.8+, sjasmplus 1.20+,
the ZX0 packer. Game texts live in `src/lang/<lang>/`, graphics are PNG/text in `assets/`, everything
media-specific (BASIC loaders, disk/tape layout) lives in `platform/`.
