/// Sfide del giorno: un tema al giorno, uguale per tutti, che ruota nell'anno.
class Sfida {
  final String tema;
  final String consiglio;
  const Sfida(this.tema, this.consiglio);
}

const kSfide = <Sfida>[
  Sfida('La tazza della colazione', 'Osservare dove la luce colpisce il bordo e dove cade l\'ombra.'),
  Sfida('Solo tre colori', 'Scegliere tre colori e ottenere tutto il resto mescolandoli.'),
  Sfida('Una foglia vista da vicino', 'Seguire le nervature: sono la sua architettura.'),
  Sfida('La mia finestra', 'Disegnare quello che si vede fuori, così com\'è oggi.'),
  Sfida('Un frutto in tre minuti', 'Niente gomma: lasciare i tratti di costruzione.'),
  Sfida('Un mandala con la simmetria', 'Attivare il mandala a 8 spicchi e partire dal centro.'),
  Sfida('Le mani', 'Disegnare la propria mano sinistra in una posa diversa ogni volta.'),
  Sfida('Un cielo al tramonto', 'Sfumare dal caldo al freddo, dall\'orizzonte verso l\'alto.'),
  Sfida('Un animale di casa', 'Prima le forme grandi, poi il pelo.'),
  Sfida('Le scarpe', 'Una scarpa vista di lato e una di tre quarti.'),
  Sfida('Un albero d\'inverno', 'I rami si assottigliano a ogni biforcazione.'),
  Sfida('Linee soltanto', 'Niente campiture: ombre fatte di tratteggi.'),
  Sfida('Un oggetto blu', 'Cercare tutti i blu diversi che contiene.'),
  Sfida('Il ritratto di qualcuno caro', 'Partire dall\'ovale e dalla linea degli occhi a metà altezza.'),
  Sfida('Una nuvola', 'Il bordo illuminato è più netto di quello in ombra.'),
  Sfida('Un vaso di fiori', 'Il vaso è un cilindro: ellissi in alto e in basso.'),
  Sfida('Un paesaggio in quattro colori', 'Ogni piano un colore: vicino, medio, lontano, cielo.'),
  Sfida('Un giardino immaginario', 'Inventare piante che non esistono.'),
  Sfida('Le chiavi di casa', 'Piccole cose, grande attenzione ai riflessi.'),
  Sfida('Un pesce colorato', 'Squame a rete, poi colore a strati.'),
  Sfida('Copiare un maestro', 'Scegliere un\'opera del corso di pittura e rifarne un dettaglio.'),
  Sfida('Disegnare a occhi socchiusi', 'Vedere solo le masse chiare e scure.'),
  Sfida('Una strada del quartiere', 'Un solo punto di fuga all\'altezza degli occhi.'),
  Sfida('Un motivo che si ripete', 'Usare un motivo nel secchiello per un fondo ricco.'),
  Sfida('Il mare', 'Le onde lontane sono più piccole e più chiare.'),
  Sfida('Una lettera miniata', 'L\'iniziale del proprio nome, decorata come nei codici antichi.'),
  Sfida('Un uccello', 'Corpo a goccia, poi testa, becco e coda.'),
  Sfida('Notte stellata', 'Partire da un fondo scuro e aggiungere la luce.'),
  Sfida('Un oggetto di vetro', 'Il vetro si disegna con i riflessi e con quello che c\'è dietro.'),
  Sfida('Un autoritratto', 'Guardarsi allo specchio e cominciare dagli occhi.'),
  Sfida('Le verdure dell\'orto', 'Forme semplici, colori pieni.'),
  Sfida('Un ricordo d\'estate', 'Un luogo, una luce, un colore dominante.'),
  Sfida('La pianta sul davanzale', 'Le foglie davanti coprono quelle dietro.'),
  Sfida('Un drago gentile', 'Inventare un personaggio con forme tonde.'),
  Sfida('Una sedia', 'Prima la scatola in prospettiva, poi la sedia dentro.'),
  Sfida('Il pane', 'Crosta calda, mollica chiara, ombre morbide.'),
  Sfida('Una spirale con lo spirografo', 'Provare due ruote e due colori sovrapposti.'),
  Sfida('Un ponte', 'Arco e riflesso nell\'acqua.'),
  Sfida('Un ritratto di profilo', 'Fronte, naso, labbra e mento: una sola linea continua.'),
  Sfida('Pioggia', 'Strisce oblique e pozzanghere che riflettono.'),
  Sfida('Una conchiglia', 'La spirale guida tutto il disegno.'),
  Sfida('Il gatto che dorme', 'Una ciambella di pelo: forme raccolte.'),
  Sfida('Un mercato', 'Tante piccole forme di colore vicine.'),
  Sfida('Una montagna', 'Neve in alto, boschi in basso, nebbia in mezzo.'),
  Sfida('Un dolce', 'Glassa lucida e briciole.'),
  Sfida('Un\'astrazione', 'Solo forme e colori che stanno bene insieme.'),
  Sfida('La lampada accesa', 'La sorgente di luce è il punto più chiaro.'),
  Sfida('Un cappello', 'Un\'ellisse per la tesa, un cilindro per la cupola.'),
  Sfida('Una farfalla simmetrica', 'Usare lo specchio verticale.'),
  Sfida('Il cortile', 'Muri, finestre, panni stesi.'),
];

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Sfida sfidaDel(DateTime d) {
  final day = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(2026, 1, 1)).inDays;
  return kSfide[((day * 17) % kSfide.length + kSfide.length) % kSfide.length];
}

/// Giorni consecutivi di disegno fino a oggi (o fino a ieri, se oggi non si è ancora disegnato).
int giorniDiFila(Set<String> giorni, DateTime oggi) {
  var d = DateTime(oggi.year, oggi.month, oggi.day);
  if (!giorni.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
  var n = 0;
  while (giorni.contains(dayKey(d))) {
    n++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return n;
}
