% =================================================================
% 1. KNOWLEDGE BASE: POKÉMON
% Struttura: pokemon(Nome, Tipo1, Tipo2, Attacco, Difesa, Velocità)
% =================================================================
pokemon(geodude, roccia, terra, 4, 5, 2).
pokemon(onix, roccia, terra, 4, 6, 4).
pokemon(bulbasaur, erba, veleno, 4, 4, 3).
pokemon(squirtle, acqua, none, 3, 4, 3).
pokemon(charmander, fuoco, none, 4, 3, 4).
pokemon(mankey, lotta, none, 5, 3, 5).
pokemon(pikachu, elettro, none, 4, 3, 5).
pokemon(gengar, spettro, veleno, 5, 3, 4).

% =================================================================
% 2. KNOWLEDGE BASE: MOSSE
% Struttura: mossa(NomeMossa, Tipo, Potenza)
% =================================================================
mossa(azione, normale, 40).
mossa(graffio, normale, 40).
mossa(azione_rapida, normale, 40).
mossa(scontro, normale, 40).
mossa(pistolacqua, acqua, 40).
mossa(colpo_karate, lotta, 50).
mossa(tuonoshock, elettro, 40).
mossa(palla_ombra, spettro, 50).

% =================================================================
% 3. ASSOCIAZIONI: POKÉMON -> MOSSE
% =================================================================
pokemon_mosse(geodude, [azione, scontro]).
pokemon_mosse(onix, [azione, scontro]).
pokemon_mosse(bulbasaur, [azione, scontro]).
pokemon_mosse(squirtle, [azione, pistolacqua]).
pokemon_mosse(charmander, [graffio, scontro]).
pokemon_mosse(mankey, [graffio, colpo_karate]).
pokemon_mosse(pikachu, [azione_rapida, tuonoshock]).
pokemon_mosse(gengar, [graffio, palla_ombra]).

% =================================================================
% 4. TABELLA DELLE EFFICACIE DEI TIPI
% =================================================================
efficacia(acqua, roccia, 2.0).
efficacia(acqua, terra, 2.0).
efficacia(acqua, fuoco, 2.0).
efficacia(fuoco, erba, 2.0).
efficacia(lotta, roccia, 2.0).
efficacia(normale, roccia, 0.5).
efficacia(elettro, terra, 0.0).    
efficacia(normale, spettro, 0.0).  

% =================================================================
% 5. MOTORE DI CALCOLO DEL DANNO
% =================================================================
calcola_moltiplicatore(_, none, 1.0) :- !.
calcola_moltiplicatore(TipoMossa, TipoDif, Moltiplicatore) :-
    efficacia(TipoMossa, TipoDif, Moltiplicatore), !.
calcola_moltiplicatore(_, _, 1.0).

efficacia_totale(TipoMossa, TipoDif1, TipoDif2, MoltiplicatoreTotale) :-
    calcola_moltiplicatore(TipoMossa, TipoDif1, M1),
    calcola_moltiplicatore(TipoMossa, TipoDif2, M2),
    MoltiplicatoreTotale is M1 * M2.

calcola_danno(Attaccante, Mossa, Difensore, DannoFinale) :-
    pokemon(Attaccante, _, _, Attacco, _, _),
    mossa(Mossa, TipoMossa, Potenza),
    pokemon(Difensore, TipoDif1, TipoDif2, _, Difesa, _),
    efficacia_totale(TipoMossa, TipoDif1, TipoDif2, Efficacia),
    DannoGreggio is (Potenza * Attacco) / Difesa,
    DannoCalcolato is (DannoGreggio * Efficacia) / 10,
    DannoFinale is round(DannoCalcolato).

% =================================================================
% 6. LOGICA DI INTELLIGENZA ARTIFICIALE (Sgancio mossa ottimale)
% =================================================================

% Predicato principale per l'IA del Computer
scegli_mossa_migliore_computer(PokeComputer, PokeUmano, MossaMigliore) :-
    pokemon_mosse(PokeComputer, MosseDisponibili),
    valuta_mosse_ia(MosseDisponibili, PokeComputer, PokeUmano, -1, none, MossaMigliore).

% Caso base: quando le mosse sono finite, restituisce la migliore accumulata
valuta_mosse_ia([], _, _, _, MossaMigliore, MossaMigliore).

% Caso ricorsivo: calcola il danno della mossa corrente e lo confronta con il massimo attuale
valuta_mosse_ia([MossaCorrente | Resto], PokeComputer, PokeUmano, MaxDannoAttuale, MossaAccumulata, MossaMigliore) :-
    calcola_danno(PokeComputer, MossaCorrente, PokeUmano, DannoCalcolato),
    ( DannoCalcolato > MaxDannoAttuale ->
        NuovoMax is DannoCalcolato,
        NuovaMossaAcc = MossaCorrente
    ;
        NuovoMax is MaxDannoAttuale,
        NuovaMossaAcc = MossaAccumulata
    ),
    valuta_mosse_ia(Resto, PokeComputer, PokeUmano, NuovoMax, NuovaMossaAcc, MossaMigliore).

% =================================================================
% 7. REGOLE DI INTERFACCIA GRAFICA E SUPPORTO LISTE
% =================================================================

% Stampa la barra degli HP vecchio stile [##########----------]
stampa_barra_hp(HP) :-
    HP_Grafici is max(0, min(20, HP)), 
    Vuoti is 20 - HP_Grafici,
    format("["),
    stampa_ripetuto(HP_Grafici, '#'),
    stampa_ripetuto(Vuoti, '-'),
    format("] (~w/20 HP)", [HP_Grafici]).

stampa_ripetuto(0, _) :- !.
stampa_ripetuto(N, Carattere) :-
    N > 0,
    format("~w", [Carattere]),
    N1 is N - 1,
    stampa_ripetuto(N1, Carattere).

% Visualizza le mosse del giocatore numerate
stampa_mosse_visive([], _).
stampa_mosse_visive([Mossa|Resto], N) :-
    format("[~w] ~w   ", [N, Mossa]),
    N1 is N + 1,
    stampa_mosse_visive(Resto, N1).

% Recupera un elemento dalla lista tramite indice numerico (1-based)
prendi_elemento_lista(1, [X|_], X) :- !.
prendi_elemento_lista(N, [_|Resto], X) :-
    N > 1,
    N1 is N - 1,
    prendi_elemento_lista(N1, Resto, X).

% Input utente validato per le mosse
scegli_mossa(MosseDisponibili, MossaScelta) :-
    format("Scegli una mossa: "),
    stampa_mosse_visive(MosseDisponibili, 1),
    format("~nInserisci il numero (con il punto!): "),
    read(Input),
    ( integer(Input), prendi_elemento_lista(Input, MosseDisponibili, MossaScelta) ->
        true
    ;
        format("Scelta non valida! Riprova.~n"),
        scegli_mossa(MosseDisponibili, MossaScelta)
    ).

% =================================================================
% 8. MOTORE DI GIOCO: INIZIO TURNO E ATTACCO GIOCATORE
% =================================================================
scatena_duello([PokeUmano | RestoUmano], HpUmano, [PokeComputer | RestoTeam], HpComputer) :-
    format("~n==================================================~n"),
    format("TU:     ~w ", [PokeUmano]), stampa_barra_hp(HpUmano), format("~n"),
    format("NEMICO: ~w ", [PokeComputer]), stampa_barra_hp(HpComputer), format("~n"),
    format("==================================================~n"),
    
    pokemon_mosse(PokeUmano, MosseDisponibili),
    scegli_mossa(MosseDisponibili, MossaScelta),
    
    calcola_danno(PokeUmano, MossaScelta, PokeComputer, DannoInflitto),
    NuovoHpComputer is HpComputer - DannoInflitto,
    format("~n~w usa ~w! Infligge ~w danni a ~w.~n", [PokeUmano, MossaScelta, DannoInflitto, PokeComputer]),
    
    dopo_attacco_giocatore([PokeUmano | RestoUmano], HpUmano, [PokeComputer | RestoTeam], NuovoHpComputer).

% =================================================================
% 9. STATO: GESTIONE DOPO ATTACCO GIOCATORE
% =================================================================

% CASO A: Il Pokémon nemico va KO MA Brock ha un sostituto
dopo_attacco_giocatore(TeamUmano, HpUmano, [PokeComputer, ProssimoComputer | RestoTeam], HpComputer) :-
    HpComputer =< 0, !,
    format("~n--------------------------------------------------~n"),
    format("Il ~w di Brock e' esausto!~n", [PokeComputer]),
    format("Brock: Niente male! Ma la mia difesa non si spezza cosi' facilmente!~n"),
    format("Brock manda in campo ~w!~n", [ProssimoComputer]),
    format("--------------------------------------------------~n"),
    scatena_duello(TeamUmano, HpUmano, [ProssimoComputer | RestoTeam], 20).

% CASO B: Il Pokémon nemico va KO ed era l'ultimo. Vittoria Totale!
dopo_attacco_giocatore(_, _, [PokeComputer], HpComputer) :-
    HpComputer =< 0, !,
    format("~n--------------------------------------------------~n"),
    format("L'ultimo ~w di Brock e' esausto!~n", [PokeComputer]),
    format("Brock: Non ci credo! Tutta la mia squadra e' crollata...~n"),
    format("CONGRATULAZIONI! HAI VINTO LA MEDAGLIA SASSATA!~n"),
    format("--------------------------------------------------~n").

% CASO C: Il Pokémon nemico è vivo. L'IA di Brock sceglie ed esegue la mossa migliore!
dopo_attacco_giocatore([PokeUmano | RestoUmano], HpUmano, [PokeComputer | RestoTeam], HpComputer) :-
    HpComputer > 0, !,
    
    % L'IA valuta le mosse e seleziona quella ottimale
    scegli_mossa_migliore_computer(PokeComputer, PokeUmano, MossaNemica),
    
    calcola_danno(PokeComputer, MossaNemica, PokeUmano, DannoSubito),
    NuovoHpUmano is HpUmano - DannoSubito,
    format("Il ~w nemico (IA) sceglie di usare ~w! ~w subisce ~w danni.~n", [PokeComputer, MossaNemica, PokeUmano, DannoSubito]),
    
    dopo_attacco_computer([PokeUmano | RestoUmano], NuovoHpUmano, [PokeComputer | RestoTeam], HpComputer).

% =================================================================
% 10. STATO: GESTIONE DOPO ATTACCO COMPUTER
% =================================================================

% CASO A: Il tuo Pokémon attuale va KO MA hai un secondo Pokémon in squadra!
dopo_attacco_computer([PokeUmano, ProssimoUmano | RestoUmano], HpUmano, TeamComputer, HpComputer) :-
    HpUmano =< 0, !,
    format("~n--------------------------------------------------~n"),
    format("Il tuo ~w non ha piu' energie ed e' esausto!~n", [PokeUmano]),
    format("Invii il prossimo Pokemon: manda in campo ~w!~n", [ProssimoUmano]),
    format("--------------------------------------------------~n"),
    scatena_duello([ProssimoUmano | RestoUmano], 20, TeamComputer, HpComputer).

% CASO B: Il tuo Pokémon va KO ed era L'ULTIMO rimasto. Sconfitta totale!
dopo_attacco_computer([PokeUmano], HpUmano, _, _) :-
    HpUmano =< 0, !,
    format("~n--------------------------------------------------~n"),
    format("Anche il tuo ultimo ~w e' esausto...~n", [PokeUmano]),
    format("Brock: Come immaginavo! Non hai piu' Pokemon utilizzabili.~n"),
    format("HAI PERSO LA SFIDA.~n"),
    format("--------------------------------------------------~n").

% CASO C: Il tuo Pokémon attuale è vivo. Si passa al prossimo round!
dopo_attacco_computer(TeamUmano, HpUmano, TeamComputer, HpComputer) :-
    HpUmano > 0, !,
    scatena_duello(TeamUmano, HpUmano, TeamComputer, HpComputer).

% =================================================================
% 11. FUNZIONE PRINCIPALE: SELEZIONE SQUADRE E INIZIO GIOCO
% =================================================================
sfida_brock :-
    format("~n==================================================~n"),
    format("Brock: Io sono Brock! Sono il Capopalestra di Plumbeoli!~n"),
    format("Hai il coraggio di sfidare la mia squadra di roccia?~n"),
    format("==================================================~n~n"),
    
    format("Scegli la tua squadra inserendo il numero (col punto!):~n"),
    format("[1] Squadra 1 (Charmander e Mankey)~n"),
    format("[2] Squadra 2 (Squirtle e Pikachu)~n"),
    format("[3] Squadra 3 (Bulbasaur e Gengar)~n~n"),
    format("La tua scelta: "),
    read(SceltaUmana),
    
    ( SceltaUmana = 1 -> SquadraScelta = [charmander, mankey]
    ; SceltaUmana = 2 -> SquadraScelta = [squirtle, pikachu]
    ; SceltaUmana = 3 -> SquadraScelta = [bulbasaur, gengar]
    ; SquadraScelta = errore
    ),
    
    ( SquadraScelta \= errore ->
        SquadraScelta = [PrimoPoke | _],
        format("~nHai scelto la squadra! Il tuo primo Pokemon e' ~w. Vai!~n", [PrimoPoke]),
        format("Brock manda in campo Geodude!~n"),
        
        scatena_duello(SquadraScelta, 20, [geodude, onix], 20)
    ;
        format("~nScelta non valida! Scegli tra 1, 2 o 3.~n"),
        sfida_brock 
    ).