#  Pokémon Battle Engine in Prolog

Un motore di simulazione di combattimenti Pokémon testuale a turni scritto interamente in **Prolog**. Il progetto si concentra sulla ricostruzione della storica sfida nella Palestra di Plumbeoli contro il Capopalestra **Brock**, implementando un sistema euristico decisionale per la gestione dei turni del computer.

Sviluppato come progetto accademico per l'esame di **Intelligenza Artificiale / Ingegneria della Conoscenza** presso l'Università degli Studi di Napoli Federico II.

---

##  Funzionalità del Progetto

- **Knowledge Base (KB) Dedicata:** Database integrato contenente le statistiche base dei Pokémon (Attacco, Difesa, Velocità, Tipi), il parco mosse e la tabella delle efficacie/debolezze dei tipi elementali.
- **Motore di Calcolo del Danno:** Calcolo dinamico del danno basato sulla formula ufficiale Pokémon riadattata, con supporto ai moltiplicatori di tipo (es. *Super Efficace* `x2.0`, *Non molto efficace* `x0.5`, *Immunità* `0.0`).
- **Macchina a Stati del Duello:** Gestione ricorsiva dei turni di gioco (Giocatore vs Computer), controllo dei punti salute (HP), switch automatico dei Pokémon esausti (KO) e condizioni di vittoria/sconfitta.
- **Interfaccia CLI Dinamica:** Grafica testuale nostalgica con barre degli HP renderizzate in tempo reale direttamente sul terminale.

---

##  Intelligenza Artificiale: Approccio Greedy

La selezione della mossa da parte della squadra di Brock è gestita tramite un **Algoritmo Greedy (Ingordo)**. 
Ad ogni turno, l'agente risolutore del computer analizza la lista delle mosse disponibili per il Pokémon attualmente in campo. Tramite il predicato ricorsivo `valuta_mosse_ia/6`, l'IA simula l'applicazione di ciascuna mossa sul Pokémon del giocatore umano, calcolando il danno finale teorico. L'algoritmo effettua una scelta ottimale locale, selezionando istantaneamente **la mossa che massimizza il danno immediato**, senza effettuare previsioni sui turni successivi (approccio a profondità orizzontale singola).

---

## 🚀 Come Avviare il Gioco

### Prerequisiti
È necessario aver installato un interprete Prolog sul proprio computer, oppure usare quello online. Si consiglia vivamente **SWI-Prolog**.

### Esecuzione
1. Clona questa repository sul tuo computer o scarica il file `Pokemon.pl`.
2. Apri il terminale all'interno della cartella del file e lancia l'interprete digitando:
   ```bash
   swipl -s Pokemon.pl

Per avviare il gioco si usa il comando sfida_brock. , nota bene si usano i '.' a fine di ogni comando 
