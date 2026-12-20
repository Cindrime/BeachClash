# Beach Clash · Registro grafico

Base main b5cf33a · iPhone verticale · Swift 5 / iOS 15+ · SpriteKit e UIKit.
Verifiche locali con Swift 6.0.3 su Linux. Il parser verifica la sintassi, non i tipi delle API Apple.

## 01 · Prerequisito completato
Il parser si fermava in Adventures.generateLocal alla riga 267. Esplicitato il parametro esterno per confrontare gli ID con quelli di serie. Filtri invariati. Prima errore nella chiusura annidata, dopo esito positivo di `swiftc -frontend -parse ios/BeachClash/*.swift`.

## Piano in corso
1. P0 · Separare atterraggio, respiro, passo, attacco e ombra. Verificare frequenze e girate.
2. P1 · Acqua, luce e materiali, effetti di impatto e camera, HUD e puntamento.
3. P0 · Integrare, controllare regressioni e verificare su iOS quando disponibile.

Nessun servizio a pagamento o distribuzione. Solo codice originale e risorse già presenti.

## 02 · Movimento completato
Sostituiti i cicli temporizzati concorrenti con fase basata sul tragitto accettato, tre andature, respiro sfalsato e affondo raccordato. Le basi restano a terra. La girata prima attraversava lo zero, ora mantiene almeno il 72% della larghezza. Attacchi, velocità e collisioni invariati.
Test eseguito con Swift 6.0.3 in modalità Swift 5 · compilare insieme BattleMotion.swift e Tests/main.swift. Passati 30/60/120 Hz sulle tre andature per fase a parità di percorso, arresto, direzione, limiti di altezza e scala. Passati 101 campioni di affondo. Frequenze simulate, non FPS misurati.

## 03 · Laguna completata
Rimosso il ritaglio SKCropNode del fiume e il doppio fondale additivo. Fondale fisso a cinque toni, due reticoli periodici, schiuma e sei riflessi fra i ponti. Luce calda e bordi in ombra. Parser e diff puliti. Geometria esercitata su Linux con API simulate, 12 nodi nuovi fra acqua, riflessi e luce. Da controllare su iOS lo scorrimento dopo 11 e 17 secondi.

## 04 · Impatti e camera completati
Otto maschere condivise al posto delle forme ridisegnate a ogni raffica. Gravità, orientamento gocce, sabbia e onda di pressione. Una sola azione per gruppo. Riduzione con Risparmio energetico e Riduci movimento. Camera smorzata separata dallo zoom. Parser e diff puliti. Formule provate a 30/60/120 Hz per rientro a zero, ampiezza da fermo e traiettorie. Da profilare durante gli attacchi simultanei.

## 05 · HUD e puntamento completati
Tabellone smaltato, corone allineate, carte conservate durante la pesca, timer e conteggi aggiornati al cambio di valore. Evidenziati zona vietata, costo mancante e schieramento valido. Confronto su Linux con poligono simulato e predicati estratti dal gioco, 3.686.400 centri di pixel su due maree, quattro stati delle torri, magie e unità. Nessuna discordanza. Da verificare la leggibilità del badge con il dito sullo schermo.

## 06 · Basi e leggibilità completate
Due sprite con texture condivise sostituiscono il gruppo di quattro nodi della base. Ombra sfumata e intarsi singoli o doppi per distinguere le squadre. Corretta la trasparenza delle basi in nebbia dopo il distacco dal corpo. Barre sopra le illustrazioni, aggiornate al cambio dei punti vita. La torre centrale avversaria aveva barra a 754 e testo a 763 su 760 punti, ora 652 e 643. Controllo numerico di tutte le posizioni delle barre delle torri, parser e test motori superati. Da validare sul dispositivo le sovrapposizioni fra truppe.

## 07 · Meteo completato
L’alta marea estende la laguna da 28 a 48 punti senza coprire i ponti. Sostituiti sei rettangoli d’acqua, ovali di nebbia e barre di calore con la superficie continua e banchi sfumati. Cinque folate persistenti al posto di una nuova forma ogni 250 ms. L’afa mantiene la luce calda fino al tramonto. Provati i materiali su API simulate, 12 nodi per il contenuto base della laguna e della luce. Rieseguiti parser, movimento, geometria e controlli diff.

## 08 · Prestazioni e verifiche ripetibili completate
Memorizzate anche le ricerche senza risultato fino al prossimo aggiornamento dei contenuti. La versione base non include sequenze _w0, _front0 o _a. Nel test isolato 100 richieste mancanti generano una sola consultazione di Content, poi il caricamento e la rimozione sono rilevati dopo l’invalidazione. Impronte, scie, polvere e cerchi usano le maschere condivise. Le scie rispettano l’alta marea.
Eseguito `bash Tests/verify.sh` dalla radice con swiftc nel PATH. Superati parsing dei sorgenti, movimento, 3.686.400 confronti geometrici e cache simulata.
