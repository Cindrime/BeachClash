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
