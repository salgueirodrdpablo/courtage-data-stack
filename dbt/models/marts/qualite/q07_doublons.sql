-- Q07 · MAJEUR · Doublons de comptes, par niveau de certitude. = v_q07_doublons
-- Un compte n'est retenu que s'il partage sa cle avec AU MOINS UN autre compte
-- qui ne lui est PAS lie (int_q07_exclusion). Un compte peut apparaitre a
-- plusieurs niveaux : le comptage se fait sur q07_doublons_resume.

with n as (select * from {{ ref('int_compte_cle') }}),
excl as (select * from {{ ref('int_q07_exclusion') }})

-- Niveau 1 : meme nom et meme date de naissance
select '1. Certain — nom + date de naissance' as niveau,
       n.nom_norm || ' | ' || cast(n.naissance as varchar) as cle,
       n.Id, n.Name, n.statut, n.creation, n.naissance, n.mail, n.npa,
       n.est_personne, n.nb_polices, n.nb_contacts, n.joignable
from n
join (select nom_norm, naissance from n
      where est_personne = true and nom_norm <> '' and naissance is not null
      group by nom_norm, naissance having count(*) > 1) g
  on g.nom_norm = n.nom_norm and g.naissance = n.naissance
where exists (select 1 from n m
              where m.nom_norm = n.nom_norm and m.naissance = n.naissance
                and m.est_personne = true and m.Id <> n.Id
                and not exists (select 1 from excl l where l.compte_a = n.Id and l.compte_b = m.Id))

union all

-- Niveau 2 : meme e-mail ET noms concordants ou meme naissance
select '2. Certain — même e-mail, nom ou naissance concordants', n.mail,
       n.Id, n.Name, n.statut, n.creation, n.naissance, n.mail, n.npa,
       n.est_personne, n.nb_polices, n.nb_contacts, n.joignable
from n
where exists (select 1 from {{ ref('int_paire_mail') }} p
              where p.id_a = n.Id and p.lies = false
                and (p.noms_concordants = true or p.meme_naissance = true)
                and not exists (select 1 from excl l where l.compte_a = p.id_a and l.compte_b = p.id_b))

union all

-- Niveau 3 : meme nom et meme NPA
select '3. Probable — nom + NPA', n.nom_norm || ' | ' || n.npa,
       n.Id, n.Name, n.statut, n.creation, n.naissance, n.mail, n.npa,
       n.est_personne, n.nb_polices, n.nb_contacts, n.joignable
from n
join (select nom_norm, npa from n
      where nom_norm <> '' and npa is not null
      group by nom_norm, npa having count(*) > 1) g
  on g.nom_norm = n.nom_norm and g.npa = n.npa
where exists (select 1 from n m
              where m.nom_norm = n.nom_norm and m.npa = n.npa and m.Id <> n.Id
                and not exists (select 1 from excl l where l.compte_a = n.Id and l.compte_b = m.Id))

union all

-- Niveau 4 : meme nom seulement (noms de plus de 5 caracteres)
select '4. À vérifier — nom seul', n.nom_norm,
       n.Id, n.Name, n.statut, n.creation, n.naissance, n.mail, n.npa,
       n.est_personne, n.nb_polices, n.nb_contacts, n.joignable
from n
join (select nom_norm from n
      where nom_norm <> '' and length(nom_norm) > 5
      group by nom_norm having count(*) > 1) g
  on g.nom_norm = n.nom_norm
where exists (select 1 from n m
              where m.nom_norm = n.nom_norm and m.Id <> n.Id
                and not exists (select 1 from excl l where l.compte_a = n.Id and l.compte_b = m.Id))
