# Beach Clash · Registro grafico

Base main b5cf33a · iPhone verticale · Swift 5 / iOS 15+ · SpriteKit e UIKit.
Verifiche locali con Swift 6.0.3 su Linux. Il parser verifica la sintassi, non i tipi delle API Apple.

## 01 · Prerequisito completato
Il parser si fermava in Adventures.generateLocal alla riga 267. Esplicitato il parametro esterno per confrontare gli ID con quelli di serie. Filtri invariati. Prima errore nella chiusura annidata, dopo esito positivo di `swiftc -frontend -parse ios/BeachClash/*.swift`.

## Punto di ripresa
Cicli 01–14 completati. Versione nativa verificata su simulatore iOS sul ramo preview/spritekit-video, commit 7927b02. La priorità successiva è misurare il comportamento su iPhone fisico durante ondate numerose, poi estendere le articolazioni ai lanciatori. Nessun intervento in corso sul ramo remoto main.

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

## 09 · Gabbiani e integrazione
Il disegno procedurale con ali prima compresse su un singolo asse ora usa due segmenti per lato con ritardo della punta e planata. In Riduci movimento mantiene la posa aperta. Superati i controlli di continuità a 30, 60 e 120 Hz e la suite completa di Tests/verify.sh. Il gesto non si sovrappone al disegno esterno unit_gabbiani.

## Prossimo intervento e priorità aperte
- P0 · Verificare su macOS con XcodeGen e Xcode. Generare in ios con `xcodegen generate`, quindi `xcodebuild -project BeachClash.xcodeproj -scheme BeachClash -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build`. Non avviare distribuzioni.
- P0 · Confrontare main con b5cf33a a pari carte, meteo e dispositivo. Riprendere arrivo di gruppo, incrocio sui due ponti, girata, attacco, torre abbattuta, pescata, supplementari e rivincita. Controllare che il tabellone non copra bersagli o messaggi. Verificare la nebbia con basi e scie, marea, vento e afa. Ripetere con Riduci movimento e Risparmio energetico.
- P1 · Misurare su iPhone con Instruments i tempi per fotogramma, picco di memoria e numero di nodi durante più ondate e dopo una rivincita. Nessuna misura hardware disponibile nel sistema Linux.
- P1 · Valutare fotogrammi originali aggiuntivi per i personaggi che usano una sola illustrazione dopo il confronto nativo. Il lavoro corrente mantiene gli asset preesistenti e non certifica le loro licenze.
- Ripristino selettivo con git revert in ordine inverso tenendo conto delle dipendenze fra texture, movimento e scie. Nessun push sul repository pubblico.

## 10 · Articolazioni e attacchi
Il precedente filmato del ramo preview/spritekit-video (06a81d2) ha confermato il funzionamento su simulatore iOS. I limiti dei cicli 01–09 erano riferiti ai test Linux.
Bagnino, Granchi e Granchio gigante usano parti articolate ricavate dalle immagini incluse e atlanti condivisi. Le sostituzioni scaricate conservano la propria grafica. Sei profili per i gesti d’attacco delle illustrazioni singole. Precarica negli ultimi 130 o 190 ms per la mischia, affondo e recupero indipendenti dalla barra vita. Nessuna variazione al danno e al tempo di rilascio del proiettile. Test Linux di movimento, ali, cache, geometria e attacchi a 30/60/120 Hz superati. Prossimo controllo sul simulatore con le due animazioni in parallelo.

## 11 · Banco di confronto
Solo su simulatore con --compare-motion. Stesso duello Bagnino contro Granchio gigante, sopra con il movimento del commit 06a81d2, sotto con le nuove articolazioni. Bersagli assegnati per corsia, nessun bot o torre, orologio comune a metà velocità per il montaggio. Suite locale e sintassi del workflow superate. Verificare che entrambe le corsie siano visibili e sincronizzate.

## 12 · Compilazione nativa
Build 50580566685 interrotta da Xcode durante l’inferenza dei tipi del ritaglio in CrabRig. Scomposta la closure in coordinate CGFloat esplicite nel ciclo di preparazione. Suite portabile rieseguita.

## 13 · Seconda iterazione dopo la registrazione
Il run 50580733450 ha compilato con Xcode e registrato entrambi i duelli. Nelle immagini i sandali si inclinavano all'incrocio e i numeri del danno coprivano il volto del bagnino. Aggiunti gomito e caviglie indipendenti mantenendo l'atlante a 486×300. Pugno in primo piano e cifre esterne al corpo. L'estensione parte prima dell'impatto previsto e raggiunge il massimo 17 ms dopo il danno se l'unità ha avuto tempo di prepararsi. Inserito un riferimento temporale nel margine escluso dal confronto. Suite portabile, controllo di progressione della carica, test di integrazione con API simulate e Riduci movimento a 30/60/120 Hz superati. Riesaminare il filmato nativo.

## 14 · Verifica del confronto finale
GitHub Actions 50581519569, commit 7927b02. Compilazione Xcode, avvio e registrazione sul simulatore completati. Verificati visivamente i due duelli, l'appoggio alternato dei sandali, l'estensione del pugno e la separazione fra cifre del danno e volti. Il confronto usa la modalità precedente in alto e quella articolata in basso nello stesso eseguibile. Nessuna interpolazione artificiale delle pose. MP4 senza audio, 1080×1350, 1025 fotogrammi decodificati in 17,08 secondi, replay a metà velocità dal secondo 8,78. Il simulatore ha acquisito a cadenza variabile, quindi la frequenza di esportazione non misura le prestazioni del telefono. Resta da controllare la leggibilità del fischio del bagnino vicino alla barra e il comportamento nei gruppi affollati. Nessun rilascio o modifica del main remoto.

## 15 · Continuità del passo e del pugno
Raccordo quadratico sulle caviglie del Bagnino per eliminare il cambio brusco di velocità della flessione all’appoggio. Attacchi leggeri preparati con 70 ms di carica, 105 ms di estensione prima del danno e 6 ms residui. Rientro più graduale anche per gli attacchi leggeri senza carica. Nessuna modifica al combattimento.
Suite Swift, cache, geometria e integrazione con API simulate superate. Campionando la curva del braccio a riposo su 20 sfasamenti del contatto, il massimo salto in gradi per fotogramma rispetto a d0e2f72 passa da 112,2 a 64,3 a 30 Hz, da 66,8 a 32,8 a 60 Hz e da 41,8 a 16,5 a 120 Hz. Misura della curva, non degli FPS del dispositivo. Priorità alla verifica sul simulatore e su iPhone. Riferimento YouTube rnvCRSJC2qg in attesa di fotogrammi accessibili.

## 16 · Verifica nativa e montaggio
GitHub Actions 50620193054 su e3516a9 completato. Verificati camminata e primo pugno del Bagnino in sequenza sul simulatore. Confronto con animazione 06a81d2, ripresa simultanea, replay a metà velocità dal secondo 8,78. Decodificati 1025 fotogrammi per ciascuna versione H.264 (1080×1350 e 640×800) e 40 per la GIF. Alcuni intervalli di acquisizione arrivano a 66 ms nella camminata inclusa nel montaggio. Il testo del fischio passa ancora davanti al cappello. Prossimo intervento previsto sul posizionamento del testo. Restano da verificare il riferimento video e la cadenza su dispositivo reale.
