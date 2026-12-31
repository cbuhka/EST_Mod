# EST Mod

Offline single-player mod for **European Seafreight Tycoon** (Godot). Press **F1** in game to open the menu.
Tested on game version 0.1.3. The in-game menu is in Russian.

[English](#english) · [Русский](#русский)

## English

**Features**

- Money: add any amount to the company account, +100k to the private account
- Maximum reputation
- Ships: refuel all, repair all, free fuel, no wear
- Crew: rest, +5000 XP, never tired
- No CEO stress
- Time speed control

**Install**

1. Back up your save.
2. Put `est_mod.gd`, `install.bat` and `uninstall.bat` next to `ESFT.exe`.
3. Run `install.bat`.
4. Start the game, load a save, press **F1**.

Run `uninstall.bat` to turn the mod off. If you move the game folder, run `install.bat` again.

**How it works**

`install.bat` creates an `override.cfg` that makes Godot load `est_mod.gd` at startup. The game's own files are not modified. If another `override.cfg` already exists, the installer stops and changes nothing.

## Русский

**Возможности**

- Деньги: любая сумма на счёт фирмы, +100 тыс. на личный счёт
- Максимальная репутация
- Корабли: заправить все, починить все, бесплатное топливо, без износа
- Экипаж: отдых, +5000 опыта, без усталости
- Без стресса директора
- Скорость времени

**Установка**

1. Сделайте копию сохранения.
2. Положите `est_mod.gd`, `install.bat` и `uninstall.bat` в папку, где лежит `ESFT.exe`.
3. Запустите `install.bat`.
4. Запустите игру, загрузите сохранение, нажмите **F1**.

Отключить мод: `uninstall.bat`. Если перенесли папку с игрой, запустите `install.bat` ещё раз.

**Как это работает**

`install.bat` создаёт файл `override.cfg`, и Godot при запуске подхватывает `est_mod.gd`. Файлы самой игры не меняются. Если в папке уже есть чужой `override.cfg`, установщик остановится и ничего не тронет.

---

Unofficial fan-made mod, not affiliated with the game's developer. No game files are included.
License: [MIT](LICENSE)
