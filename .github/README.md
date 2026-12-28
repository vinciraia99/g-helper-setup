# G-Helper Setup

[![Setup](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml/badge.svg)](https://github.com/vinciraia99/g-helper-setup/actions/workflows/setup.yml)
[![Antivirus: esito dell'ultima release](https://img.shields.io/endpoint?url=https%3A%2F%2Fgithub.com%2Fvinciraia99%2Fg-helper-setup%2Freleases%2Flatest%2Fdownload%2Fantivirus.json)](https://github.com/vinciraia99/g-helper-setup/releases/latest)

Italiano · [English](README.en.md)

> [!IMPORTANT]
> **Questo è un fork non ufficiale di [seerge/g-helper](https://github.com/seerge/g-helper), che aggiunge un setup di
> installazione.** G-Helper è opera di [seerge](https://github.com/seerge), che non è coinvolto in questa versione. Il
> programma non è modificato: il setup contiene l'exe originale, con la firma digitale dell'autore. I problemi del setup
> vanno segnalati [qui](https://github.com/vinciraia99/g-helper-setup/issues), quelli del programma nel
> [progetto originale](https://github.com/seerge/g-helper/issues).

G-Helper è un'alternativa leggera ad Armoury Crate per i portatili Asus: modalità di prestazioni, ventole, GPU, schermo,
limite di carica della batteria e retroilluminazione. È già disponibile in italiano e usa la lingua di Windows. La guida
completa è nella [documentazione originale](../docs/README.md).

## Installazione

> [!NOTE]
> **Controllo antivirus:** ogni nuova release viene controllata con Microsoft Defender e VirusTotal **prima** di essere pubblicata, e
> se non supera il controllo non esce. Il badge indica l'esito dell'ultima release e il massimo di segnalazioni su un file:
> qualche sospetto statistico è frequente sugli exe non firmati. I risultati completi sono nelle note della
> [release](https://github.com/vinciraia99/g-helper-setup/releases/latest). Nessun antivirus può garantire che un file sia sicuro.

Scarica `GHelper-<versione>-Setup.exe` dalla pagina
[Releases](https://github.com/vinciraia99/g-helper-setup/releases/latest) ed eseguilo. Il setup è in **italiano e inglese**:
la lingua si sceglie all'avvio. Non è firmato digitalmente, quindi SmartScreen può chiedere conferma (*Ulteriori
informazioni → Esegui comunque*).

<p>
  <img src="images/setup-options-it.png" width="49%" alt="Setup: scelta dell'icona sul desktop e della rimozione di Armoury Crate">
  <img src="images/setup-done-it.png" width="49%" alt="Setup: installazione completata, con l'opzione per avviare G-Helper">
</p>

### Cosa fa il setup

- Chiude G-Helper, se è aperto.
- Scarica da Microsoft e installa .NET Desktop Runtime, se manca.
- Installa G-Helper in `C:\Program Files\GHelper` (la cartella si può cambiare), con il collegamento nel menu Start e il
  disinstallatore.
- **Facoltativo**: crea l'icona sul desktop.
- **Facoltativo**: rimuove Armoury Crate, come spiegato sotto.

La disinstallazione rimuove il programma e le sue attività pianificate, ma non le impostazioni in `%APPDATA%\GHelper`.

### Rimuovere Armoury Crate

L'opzione è disattivata di base. Se la scegli, il setup scarica lo
[strumento ufficiale di Asus](https://www.asus.com/support/faq/1041654/), ne verifica la firma digitale e lo apre alla fine.
Sei tu a confermare nella sua finestra, poi il PC si riavvia: salva prima il lavoro.

> [!WARNING]
> Lo strumento rimuove anche i componenti di Asus per luci e ventole, che servono sui PC fissi con scheda madre Asus.

## Aggiornamenti

- **Dall'app**: G-Helper controlla da solo le release originali e si aggiorna. Windows può chiedere i diritti di
  amministratore, perché la cartella è protetta di proposito: G-Helper registra un'attività che avvia il suo exe con i
  privilegi di sistema, quindi gli altri programmi non devono poterlo sostituire.
- **Setup**: ogni 6 ore [`setup.yml`](workflows/setup.yml) controlla se l'originale ha una nuova release, verifica la firma
  dell'exe, prova il setup e lo pubblica. La versione è quella dell'originale con `-fork`, per esempio `0.291-fork`.
- **Antivirus**: prima di ogni release il setup e l'exe originale passano da Microsoft Defender e da VirusTotal; l'esito è
  nelle note della release. Riduce i rischi, ma non garantisce che un file sia sicuro.

## Licenza

[GPL-3.0](../LICENSE), come l'originale. Il codice sorgente dell'exe distribuito è nel tag corrispondente di
[seerge/g-helper](https://github.com/seerge/g-helper/tags). Né il progetto originale né questo fork sono affiliati ad Asus.
