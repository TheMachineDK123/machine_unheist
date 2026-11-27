<div align="center">

# machine_unheist

**Et heist i Union Depository til FiveM.** Bryd ind gennem muren, tag elevatoren ned, spræng cellerne og boksen op og tøm vognene.

![FiveM](https://img.shields.io/badge/FiveM-cerulean-F40552?style=flat-square)
![ESX](https://img.shields.io/badge/framework-ESX-2C3E50?style=flat-square)
![st_libs](https://img.shields.io/badge/UI-st__libs-8957E5?style=flat-square)

</div>

---

## Sådan foregår heistet

1. **Muren:** kør skærekøretøjet (`config.cutter`) hen til muren ved `breachCoords` og bryd igennem.
2. **Elevatoren:** tag elevatoren ned i bygningen (`config.elevator`).
3. **Cellerne:** placer C4 på celledørene. De springer efter `config.cellTimeout`.
4. **Boksen:** placer C4 på boksdøren (`config.vault`). Den springer efter `timeout`.
5. **Vognene:** tøm vognene med kontanter eller guld (`config.trays`). Udbetalingen går til den ESX-konto, du vælger (standard `black_money`).

Heistet kan kun køres én gang pr. genstart.

## Krav

- ESX
- st_libs (3D-tekst og notifikationer)

## Installation

1. Læg mappen i `resources`.
2. Tilføj `ensure machine_unheist` i `server.cfg` (efter `st_libs`).
3. Gennemgå `config.lua`: politijob, belønning, placeringer og tider.

## Exports

Andre scripts kan spørge, hvordan heistet står (server-side):

| Export | Svar |
| --- | --- |
| `exports.machine_unheist:isVaultOpen()` | `true` når boksen er sprængt op |
| `exports.machine_unheist:isCrew(src)` | `true` når spilleren er med i heistet |

Navnet foran `:` er mappens navn. Kalder du mappen noget andet, skal du bruge det navn.

## Virker sammen med

**[mach1ne_counterfeit](https://github.com/TheMachineDK123/mach1ne_counterfeit)**: falske penge med eget værksted. Trykpressen kan kun skaffes her: den står inde i boksen og kan afmonteres, mens boksen er åben. Sæt `Config.Heist.resource = 'machine_unheist'` i counterfeit.

## Debug

Sæt `config.debug = true` for at se zoner og punkter. I `config.debugData` kan du markere trin som allerede klaret, så du kan teste et trin ad gangen.
