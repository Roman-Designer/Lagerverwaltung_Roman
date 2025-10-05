
begin transaction;

insert into bestellung (kunde_id, id)
values (1, 1);


insert into bestellposition (bestellung_id, artikel_id, menge, einzelpreis)
select 1, id, 5, verkaufspreis from artikel where id = 1;

insert into bestellposition (bestellung_id, artikel_id, menge, einzelpreis)
select 1, id, 2, verkaufspreis from artikel where id = 2;

insert into bestellposition (bestellung_id, artikel_id, menge, einzelpreis)
select 1, id, 50, verkaufspreis from artikel where id = 3;


update artikel
set lagerbestand = lagerbestand - 5 where id = 1;

update artikel
set lagerbestand = lagerbestand - 2 where id = 2;

update artikel
set lagerbestand = lagerbestand - 50 where id = 3;


insert into lagerbewegung (artikel_id, bestellung_id, menge, typ)
select artikel_id, bestellung_id, - menge, 'verkauf'
from bestellposition
where bestellung_id = 1;


update bestellung
set gesamtwert = (
select sum (menge * einzelpreis)
from bestellposition
where bestellung_id = 1)
where id = 1;


update kunde
set aktueller_kredit = aktueller_kredit + (select gesamtwert from bestellung where id = 1)
where id = 1; 


update bestellung
set status = 'verarbeitet'
where id = 1;


commit;

