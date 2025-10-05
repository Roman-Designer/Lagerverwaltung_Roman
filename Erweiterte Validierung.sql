


-- Erweiterte Validierung

-- hier produziere ich bewußt einen Fehler zum Testen, die Constrains sorgen automatisch für ein Rollback
begin transaction;

update artikel 
set lagerbestand = lagerbestand - 1000 where id = 1;

commit;


begin transaction;

update kunde
set aktueller_kredit = 100000 where id = 1;

commit;





-- Stornierung


begin transaction;


update artikel 
set lagerbestand = lagerbestand + (
    select sum(menge) from bestellposition
    where artikel.id = artikel_id and bestellung_id = 1)
where id in (select artikel_id from bestellposition where bestellung_id = 1);


insert into lagerbewegung (artikel_id, bestellung_id, menge, typ)
select artikel_id, bestellung_id, menge, 'storno'
from bestellposition
where bestellung_id = 1;


update kunde
set aktueller_kredit = aktueller_kredit - (
    select gesamtwert from bestellung where id = 1)
where id = (select kunde_id from bestellung where id = 1);


update bestellung 
set status = 'storniert' where id = 1;


commit;




-- Reporting und Konsistenzprüfung



-- Artikel die unter Mindestbestand gefallen sind (Nachbestellung nötig)
select * from artikel Where lagerbestand < mindestbestand;

-- zu überprüfen alternativ auch anzeigen lassen, den Bestand wo alles noch passt
--select * from artikel Where lagerbestand >= mindestbestand;




-- Kunden die ihr Kreditlimit fast ausgeschöpft haben (>90%)
select * from kunde where aktueller_kredit >= kreditlimit * 0.9;


-- Umsatz des heutigen Tages
select sum (gesamtwert)
from bestellung
where date(datum) = date('now') and status = 'verarbeitet';




-- Konsistenzprüfung: Stimmen Lagerbewegungen mit aktuellem Bestand überein? 



-- der Startbestand muss in der lagerbewegung auch mitberücksichtigt werden (optimalerweise gleich nach dem erstellen der Artikel mit den Stückzahlen)
insert into lagerbewegung (artikel_id, menge, typ)
values  (1, 100, 'Startbestand'),
        (2, 50, 'Startbestand'),
        (3, 1000, 'Startbestand');


select artikel.id, artikel.name, artikel.lagerbestand, sum(lagerbewegung.menge),
artikel.lagerbestand = sum(lagerbewegung.menge)
from artikel
left join lagerbewegung on artikel.id = lagerbewegung.artikel_id
group by artikel.id, artikel.name, artikel.lagerbestand;

